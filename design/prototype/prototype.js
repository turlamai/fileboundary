'use strict';
const panels=JSON.parse(document.querySelector('#panels').textContent);
const $=id=>document.getElementById(id);
const messages={ready:'等待操作 · Ready',busy:'运行中（模拟） · Busy',done:'示例操作结束；未执行真实验证 · Demo only',partial:'示例：结果不完整 · Partial',error:'示例：操作失败 · Failed',permission:'示例：权限不足 · Permission limited'};
function state(value){$('state').value=value;$('result').textContent=messages[value]}
function show(id){const p=panels.find(row=>row[0]===id);if(!p)return;$('heading').textContent=p[1];$('subtitle').textContent=p[2]+' · 仅供界面评审';$('fields').replaceChildren();for(const label of p[3]){const row=document.createElement('label');row.className='field';const span=document.createElement('span');span.textContent=label;const input=document.createElement('input');input.readOnly=true;input.placeholder='合成路径示例 · Sample only';row.append(span,input);$('fields').append(row)}$('action').hidden=!p[4];$('action').textContent=p[4];document.querySelectorAll('[data-panel]').forEach(b=>b.setAttribute('aria-current',String(b.dataset.panel===id)));state('ready')}
document.querySelectorAll('[data-panel]').forEach(b=>b.addEventListener('click',()=>show(b.dataset.panel)));
$('state').addEventListener('change',()=>state($('state').value));$('action').addEventListener('click',()=>state('done'));$('theme').addEventListener('click',()=>{document.documentElement.dataset.theme=document.documentElement.dataset.theme==='dark'?'light':'dark'});document.documentElement.dataset.theme=matchMedia('(prefers-color-scheme: dark)').matches?'dark':'light';show('scan');
