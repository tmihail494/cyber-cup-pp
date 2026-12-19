'use strict';
let catalog = [], selected = new Set();
const $ = id => document.getElementById(id);
function render() {
  const items = catalog.filter(t => selected.has(t.id));
  $('cart-items').replaceChildren();
  if (!items.length) $('cart-items').textContent = 'Турниры не выбраны';
  for (const t of items) {
    const row = document.createElement('div'); row.className = 'cart-row';
    const label = document.createElement('span'); label.textContent = `${t.name} — ${t.fee} ₽`;
    const btn = document.createElement('button'); btn.type = 'button'; btn.className = 'button'; btn.textContent = 'Удалить';
    btn.onclick = () => { selected.delete(t.id); render(); }; row.append(label, btn); $('cart-items').append(row);
  }
  $('count').textContent = items.length;
  $('total').textContent = items.reduce((sum,t)=>sum+t.fee,0) + ' ₽';
  document.querySelectorAll('.add-cart').forEach(b=>{b.disabled=selected.has(b.dataset.id); b.textContent=b.disabled?'Выбран':'Выбрать турнир';});
}
async function init(){
  try { const r=await fetch('tournaments.json'); if(!r.ok) throw Error(); catalog=await r.json(); render(); }
  catch { $('message').textContent='Не удалось загрузить каталог. Запустите сайт через сервер.'; }
}
document.querySelectorAll('.add-cart').forEach(b=>b.onclick=()=>{if(catalog.some(t=>t.id===b.dataset.id)){selected.add(b.dataset.id);render();}});
$('application').addEventListener('submit',async e=>{
  e.preventDefault(); const f=e.currentTarget, data=Object.fromEntries(new FormData(f));
  data.players=data.players.split('\n').map(s=>s.trim()).filter(Boolean); data.tournaments=[...selected];
  if(!selected.size || data.players.length!==5 || new Set(data.players).size!==5){$('message').textContent='Выберите турнир и укажите пять разных игроков.';return;}
  const button=f.querySelector('button'); button.disabled=true;
  try {const r=await fetch('/api/applications',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify(data)});const result=await r.json();if(!r.ok)throw Error(result.error||'Ошибка');$('message').textContent=`Заявка ${result.id} принята сервером. Сумма: ${result.total} ₽. Данные не сохраняются.`;selected.clear();f.reset();render();}
  catch(err){$('message').textContent='Заявка не отправлена: '+err.message; } finally {button.disabled=false;}
});
init();
