#lang racket/base

;; CI-runnable decrypt format matrix (issue #52): synthetic wrapped
;; fixtures for PPTX, XLSX, plain ZIP and the xref-stream PDF salvage
;; path. Unlike decrypt-test.rkt (pinned real specimens, owner machines
;; only per ADR-0007/0009) every fixture here is synthesized in-test
;; from a synthetic pad, so the matrix runs on any platform and in CI.
;; Geometry follows the measured variant-C wrapper: whole-file pad XOR,
;; then the wrapper's 512-byte header replaces the file head.

(require rackunit
         racket/file
         racket/list
         racket/path
         racket/port
         racket/string
         file/gzip
         file/unzip
         file/zip
         "../src/engine/decrypt.rkt")

;; ---------- synthetic pad and wrapper ----------

;; full 512-column pad, deterministic and non-trivial; XOR is its own
;; inverse so wrap/decrypt round-trips exactly
(define matrix-pad
  (for/hash ([c (in-range 512)])
    (values c (remainder (+ 17 (* 131 c)) 256))))

(check-equal? (hash-count matrix-pad) 512)

;; the measured variant-C wrapper: magic 63 14 23 65, zone=21 (le16),
;; tail=491 (le16) so zone+tail=512, then "E-SafeNet" at bytes 12..20;
;; the body from 512 on is (xor-pad plain)
(define (wrap-variant-c plain)
  (define head (make-bytes 512))
  (bytes-copy! head 0 #"\x63\x14\x23\x65" 0 4)
  (bytes-set! head 4 21)
  (bytes-set! head 6 235)
  (bytes-set! head 7 1)
  (for ([i (in-range 12 21)])
    (bytes-set! head i (char->integer (string-ref "E-SafeNet" (- i 12)))))
  (bytes-append head (subbytes (xor-pad plain matrix-pad) 512)))

;; deterministic incompressible filler: constant bytes would deflate to
;; a few dozen bytes and pull every later local header into the zone
(define (filler-bytes n)
  (random-seed 20261203)
  (define bs (make-bytes n))
  (for ([i (in-range n)])
    (bytes-set! bs i (random 256)))
  bs)

;; near-incompressible XML padding: random hex carries ~4 bits/char, so
;; n chars deflate to ~n/2 bytes — sized so the leading docProps member's
;; compressed size pushes every later local header past the 512-byte
;; wrapper zone regardless of the deflate implementation; seeded, so
;; fixtures are deterministic
(define (hex-pad n seed)
  (random-seed seed)
  (define digits #"0123456789abcdef")
  (define bs (make-bytes n))
  (for ([i (in-range n)])
    (bytes-set! bs i (bytes-ref digits (random 16))))
  (bytes->string/utf-8 bs))

;; ---------- zip assembly helper ----------

;; zip the given relative members (written under a temp work directory,
;; so names travel exactly as given); pad each payload with an XML
;; comment when size padding is requested
(define (zip-members work-tag members)
  (define d (build-path (find-system-path 'temp-dir)
                        (string-append "fb-matrix-" work-tag)))
  (for ([m (in-list members)])
    (define p (build-path d (car m)))
    (make-directory* (path-only p))
    (call-with-output-file p
      (lambda (out) (write-bytes (cdr m) out)) #:exists 'truncate))
  (define z (build-path d "archive.zip"))
  (with-handlers ([exn:fail? void]) (delete-file z))
  (parameterize ([current-directory d])
    (apply zip z (map car members)))
  (file->bytes z))

;; ---------- read-back helper ----------

;; member bytes by name from a zip byte source (exactness gate for the
;; rebuilt output)
(define (zip-member-bytes zip-bytes wanted)
  (define found (make-hash))
  (define in (open-input-bytes zip-bytes))
  (unzip in
         (lambda (name is-dir? port)
           (hash-set! found (bytes->string/utf-8 name)
                      (and (not is-dir?) (port->bytes port)))))
  (hash-ref found wanted #f))

;; ---------- PPTX (ooxml flavor, same zip path as DOCX/XLSX) ----------

;; layout mirrors the measured OOXML shape: the leading docProps member
;; sits in the header zone (rebuilt as a stored placeholder — metadata,
;; never document content), every presentation part starts past the
;; zone and must come back byte-exact
(define pptx-members
  (list
   (cons "docProps/app.xml"
         (string->bytes/utf-8
          (string-append
           "<?xml version=\"1.0\" encoding=\"UTF-8\" standalone=\"yes\"?>\n"
           "<Properties xmlns=\"http://schemas.openxmlformats.org/officeDocument/2006/extended-properties\"/>"
           "<!--" (hex-pad 1200 20261203) "-->")))
   (cons "[Content_Types].xml"
         (string->bytes/utf-8
          (string-append
           "<?xml version=\"1.0\" encoding=\"UTF-8\" standalone=\"yes\"?>\n"
           "<Types xmlns=\"http://schemas.openxmlformats.org/package/2006/content-types\">"
           "<Default Extension=\"xml\" ContentType=\"application/xml\"/>"
           "<Default Extension=\"rels\" ContentType=\"application/vnd.openxmlformats-package.relationships+xml\"/>"
           "<Override PartName=\"/ppt/presentation.xml\" ContentType=\"application/vnd.openxmlformats-officedocument.presentationml.presentation.main+xml\"/>"
           "<Override PartName=\"/ppt/slides/slide1.xml\" ContentType=\"application/vnd.openxmlformats-officedocument.presentationml.slide+xml\"/>"
           "</Types>")))
   (cons "_rels/.rels"
         (string->bytes/utf-8
          (string-append
           "<?xml version=\"1.0\" encoding=\"UTF-8\" standalone=\"yes\"?>\n"
           "<Relationships xmlns=\"http://schemas.openxmlformats.org/package/2006/relationships\">"
           "<Relationship Id=\"rId1\" Type=\"http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument\" Target=\"ppt/presentation.xml\"/>"
           "</Relationships>")))
   (cons "ppt/presentation.xml"
         (string->bytes/utf-8
          (string-append
           "<?xml version=\"1.0\" encoding=\"UTF-8\" standalone=\"yes\"?>\n"
           "<p:presentation xmlns:p=\"http://schemas.openxmlformats.org/presentationml/2006/main\" saveSubsetFonts=\"true\"/>")))
   (cons "ppt/slides/slide1.xml"
         (string->bytes/utf-8
          (string-append
           "<?xml version=\"1.0\" encoding=\"UTF-8\" standalone=\"yes\"?>\n"
           "<p:sld xmlns:p=\"http://schemas.openxmlformats.org/presentationml/2006/main\"><p:cSld><p:spTree/></p:cSld></p:sld>"
           "<!--" (hex-pad 400 20261205) "-->")))))

(define pptx-plain (zip-members "pptx" pptx-members))
(check-equal? (subbytes pptx-plain 0 4) #"PK\x03\x04")

(define pptx-wrapped (wrap-variant-c pptx-plain))
(define pptx (decrypt-ooxml pptx-wrapped matrix-pad))

(check-equal? (hash-ref pptx 'kind) "ooxml")
;; file/zip emits an explicit directory entry on first use of each
;; subdirectory (docProps/ _rels/ ppt/ ppt/slides/) — 4 dirs + 5 files
(check-equal? (hash-ref pptx 'total) 9)
(check-equal? (hash-ref pptx 'verified) 9)
(check-equal? (hash-ref pptx 'lostEntries) null)
(check-equal? (hash-ref pptx 'decryptedInner) 0)
;; the leading docProps directory + member sat in the zone and were
;; rebuilt (empty dir + stored placeholder), not verbatim
(check-equal? (hash-ref pptx 'rebuiltEntries) 2)
(check-true (andmap (lambda (e) (hash-ref e 'crcOk))
                    (hash-ref pptx 'entries)))

;; the rebuilt package reads back as a zip and every presentation part
;; is byte-exact (placeholder only for the head-zone metadata entry)
(define pptx-out (hash-ref pptx 'bytes))
(for ([m (in-list (cdr pptx-members))])
  (check-equal? (zip-member-bytes pptx-out (car m)) (cdr m)))
(define pptx-app (zip-member-bytes pptx-out "docProps/app.xml"))
(check-not-false (regexp-match? #rx#"^<\\?xml version" pptx-app))
(check-not-false (regexp-match? #rx#"<Properties/>" pptx-app))

;; ---------- XLSX (completes the combined format matrix) ----------

(define xlsx-members
  (list
   (cons "docProps/app.xml"
         (string->bytes/utf-8
          (string-append
           "<?xml version=\"1.0\" encoding=\"UTF-8\" standalone=\"yes\"?>\n"
           "<Properties xmlns=\"http://schemas.openxmlformats.org/officeDocument/2006/extended-properties\"/>"
           "<!--" (hex-pad 1200 20261204) "-->")))
   (cons "[Content_Types].xml"
         (string->bytes/utf-8
          (string-append
           "<?xml version=\"1.0\" encoding=\"UTF-8\" standalone=\"yes\"?>\n"
           "<Types xmlns=\"http://schemas.openxmlformats.org/package/2006/content-types\">"
           "<Default Extension=\"xml\" ContentType=\"application/xml\"/>"
           "<Default Extension=\"rels\" ContentType=\"application/vnd.openxmlformats-package.relationships+xml\"/>"
           "<Override PartName=\"/xl/workbook.xml\" ContentType=\"application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml\"/>"
           "</Types>")))
   (cons "_rels/.rels"
         (string->bytes/utf-8
          (string-append
           "<?xml version=\"1.0\" encoding=\"UTF-8\" standalone=\"yes\"?>\n"
           "<Relationships xmlns=\"http://schemas.openxmlformats.org/package/2006/relationships\">"
           "<Relationship Id=\"rId1\" Type=\"http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument\" Target=\"xl/workbook.xml\"/>"
           "</Relationships>")))
   (cons "xl/workbook.xml"
         (string->bytes/utf-8
          (string-append
           "<?xml version=\"1.0\" encoding=\"UTF-8\" standalone=\"yes\"?>\n"
           "<workbook xmlns=\"http://schemas.openxmlformats.org/spreadsheetml/2006/main\" "
           "xmlns:r=\"http://schemas.openxmlformats.org/officeDocument/2006/relationships\">"
           "<sheets><sheet name=\"matrix\" sheetId=\"1\" r:id=\"rId1\"/></sheets></workbook>")))
   (cons "xl/worksheets/sheet1.xml"
         (string->bytes/utf-8
          (string-append
           "<?xml version=\"1.0\" encoding=\"UTF-8\" standalone=\"yes\"?>\n"
           "<worksheet xmlns=\"http://schemas.openxmlformats.org/spreadsheetml/2006/main\"><sheetData>"
           "<row r=\"1\"><c r=\"A1\" t=\"inlineStr\"><is><t>matrix</t></is></c></row>"
           "</sheetData></worksheet>"
           "<!--" (hex-pad 400 20261206) "-->")))))

(define xlsx-plain (zip-members "xlsx" xlsx-members))
(define xlsx-wrapped (wrap-variant-c xlsx-plain))
(define xlsx (decrypt-ooxml xlsx-wrapped matrix-pad))

(check-equal? (hash-ref xlsx 'kind) "ooxml")
(check-equal? (hash-ref xlsx 'total) 9)
(check-equal? (hash-ref xlsx 'verified) 9)
(check-equal? (hash-ref xlsx 'lostEntries) null)
(check-equal? (hash-ref xlsx 'rebuiltEntries) 2)
(check-true (andmap (lambda (e) (hash-ref e 'crcOk))
                    (hash-ref xlsx 'entries)))

(define xlsx-out (hash-ref xlsx 'bytes))
(for ([m (in-list (cdr xlsx-members))])
  (check-equal? (zip-member-bytes xlsx-out (car m)) (cdr m)))
;; the workbook really is in there
(check-true (regexp-match? #rx"<sheet name=\"matrix\""
                           (zip-member-bytes xlsx-out "xl/workbook.xml")))

;; ---------- plain ZIP (non-OOXML zip flavor) ----------

;; a 2 KiB incompressible filler leads the archive: its data starts
;; inside the destroyed zone, so it is reported lost (never fabricated);
;; the two payload entries start past the zone and must round-trip
;; byte-exact through the zip flavor
(define plain-members
  (list (cons "dummy.bin" (filler-bytes 2048))
        (cons "payload/hello.txt" #"plain zip payload 42\n")
        (cons "payload/data.bin"
              (apply bytes-append
                     (for/list ([i (in-range 64)])
                       (bytes i (modulo (* i 7) 256) 0 255))))))
(define zip-plain (zip-members "zip" plain-members))
(define zip-wrapped (wrap-variant-c zip-plain))
(define zip-res (decrypt-zip zip-wrapped matrix-pad))

(check-equal? (hash-ref zip-res 'kind) "zip")
(check-equal? (hash-ref zip-res 'total) 4)
;; filler lost in the zone; the payload/ directory entry and both
;; payload entries verified
(check-equal? (hash-ref zip-res 'verified) 3)
(check-equal? (hash-ref zip-res 'lostEntries) (list "dummy.bin"))
(check-equal? (hash-ref zip-res 'decryptedInner) 0)
(check-equal?
 (for/sum ([e (in-list (hash-ref zip-res 'entries))]
           #:when (and (hash-ref e 'lost) (not (hash-ref e 'crcOk))))
   1)
 1)

;; the output zip omits the lost member and carries the survivors
;; byte-exact
(define zip-out-bytes (hash-ref zip-res 'bytes))
(check-false (zip-member-bytes zip-out-bytes "dummy.bin"))
(check-equal? (zip-member-bytes zip-out-bytes "payload/hello.txt")
              #"plain zip payload 42\n")
(check-equal? (zip-member-bytes zip-out-bytes "payload/data.bin")
              (cdr (list-ref plain-members 2)))

;; ---------- PDF: xref-stream salvage accounting (CI-runnable #62 shape) ----------

;; W [1 3 2] record fields: type, 3-byte offset/objstm, 2-byte gen/index
(define (u24 n)
  (bytes (bitwise-and (arithmetic-shift n -16) 255)
         (bitwise-and (arithmetic-shift n -8) 255)
         (bitwise-and n 255)))
(define (u16 n)
  (bytes (bitwise-and (arithmetic-shift n -8) 255)
         (bitwise-and n 255)))
(define (adler32 bs)
  (define-values (a b)
    (for/fold ((a 1) (b 0))
              ((c (in-bytes bs)))
      (values (modulo (+ a c) 65521) (modulo (+ b a c) 65521))))
  (+ (* b 65521) a))
(define (zlib-deflate bs)
  (define out (open-output-bytes))
  (write-byte #x78 out)
  (write-byte #x9C out)
  (define-values (_in _out _crc) (deflate (open-input-bytes bs) out))
  (define n (adler32 bs))
  (bytes-append (get-output-bytes out)
                (bytes (bitwise-and (arithmetic-shift n -24) 255)
                       (bitwise-and (arithmetic-shift n -16) 255)
                       (bitwise-and (arithmetic-shift n -8) 255)
                       (bitwise-and n 255))))
(define (xrec t f2 f3)
  (bytes-append (bytes t) (u24 f2) (u16 f3)))

(define xstm-head (string->bytes/utf-8 (make-string 512 #\A)))
(define xstm-o1
  (string->bytes/utf-8 "1 0 obj\n<< /Type /Pages /Kids [2 0 R] /Count 1 >>\nendobj\n"))
(define xstm-o2
  (string->bytes/utf-8 "2 0 obj\n<< /Type /Page /Parent 1 0 R /Contents 7 0 R >>\nendobj\n"))
(define xstm-o3
  (string->bytes/utf-8 "3 0 obj\n<< /Length 8 >>\nstream\nBT ET\nendstream\nendobj\n"))
(define xstm-resident #"4 0 << /Kind /Marker >>\n")
(define xstm-inner (zlib-deflate xstm-resident))
(define xstm-o8
  (bytes-append
   (string->bytes/utf-8
    (string-append
     "8 0 obj\n<< /Type /ObjStm /N 1 /First 4 /Filter /FlateDecode /Length "
     (number->string (bytes-length xstm-inner)) " >>\nstream\n"))
   xstm-inner
   #"\nendstream\nendobj\n"))
(define xstm-o9-dict
  (string-append
   "9 0 obj\n<< /Filter /FlateDecode /Index [0 6 7 3] /Root 5 0 R /Size 10"
   " /Type /XRef /W [1 3 2] >>\nstream\n"))
(define xstm-segs (list xstm-head xstm-o1 xstm-o2 xstm-o3 xstm-o8))
(define (xstm-off target)
  (let loop ((acc 0) (ss xstm-segs))
    (if (eq? (car ss) target)
        acc
        (loop (+ acc 1 (bytes-length (car ss))) (cdr ss)))))
;; records for /Index [0 6 7 3]: objects 0-5 and 7-9; the catalog (5,
;; /Root) and the page content stream (7) claim head-zone offsets
(define xstm-recs
  (apply bytes-append
         (list (xrec 0 0 0)
               (xrec 1 (xstm-off xstm-o1) 0)
               (xrec 1 (xstm-off xstm-o2) 0)
               (xrec 1 (xstm-off xstm-o3) 0)
               (xrec 2 8 0)
               (xrec 1 100 0)
               (xrec 1 250 0)
               (xrec 1 (xstm-off xstm-o8) 0)
               (xrec 1 (+ (xstm-off xstm-o8) (bytes-length xstm-o8) 1) 0))))
(define xstm-payload (zlib-deflate xstm-recs))
(define xstm-o9
  (bytes-append
   (string->bytes/utf-8 xstm-o9-dict)
   xstm-payload
   #"\nendstream\nendobj\n"))
(define xstm-body
  (xor-pad
   (apply bytes-append
          (add-between (append xstm-segs (list xstm-o9)) #"\n"))
   matrix-pad))
(define xstm-ok (decrypt-pdf xstm-body matrix-pad))
(check-equal? (hash-ref xstm-ok 'pages) 1)
(check-equal? (hash-ref xstm-ok 'xrefBad) 0)
;; the surviving xref stream was decoded and trusted for accounting
(check-true (hash-ref xstm-ok 'xrefstmUsed))
;; objects 5 (catalog) and 7 (content stream) sat in the destroyed zone
(check-equal? (hash-ref xstm-ok 'headLost) '(5 7))
;; only object 7 is referenced by a survivor: the blank-page signal
(check-equal? (hash-ref xstm-ok 'danglingRefs) '(7))
