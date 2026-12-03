const pages = Array.from(document.querySelectorAll('[data-page]'));
const previous = document.getElementById('previous-page');
const next = document.getElementById('next-page');
const select = document.getElementById('page-select');
const image = document.getElementById('brochure-page');
const textVersion = document.getElementById('texte');
let page = 0;
function showPage(index, updateAddress = true) {
  if (!Number.isInteger(index) || index < 0 || index >= pages.length) return;
  page = index;
  const selected = pages[index];
  image.src = selected.dataset.preview;
  image.alt = selected.dataset.description;
  document.getElementById('full-page-link').href = selected.href;
  document.getElementById('page-status').textContent = selected.dataset.title + ' · ' + (index + 1) + ' / ' + pages.length;
  pages.forEach((item, i) => {
    if (i === index) item.setAttribute('aria-current', 'page');
    else item.removeAttribute('aria-current');
  });
  document.getElementById('contact-hotspots').hidden = index !== pages.length - 1;
  select.selectedIndex = index;
  previous.disabled = index === 0;
  next.disabled = index === pages.length - 1;
  if (updateAddress) history.replaceState(null, '', '#page-' + (index + 1));
}
function followAddress() {
  const match = /^#page-([1-6])$/.exec(location.hash);
  if (match) showPage(Number(match[1]) - 1, false);
  else if (['#texte','#entreprise','#missions','#equipements','#methode','#contacts'].includes(location.hash)) {
    textVersion.open = true;
    document.getElementById(location.hash.slice(1)).scrollIntoView();
  }
}
pages.forEach((item, i) => item.addEventListener('click', event => {
  if (event.ctrlKey || event.metaKey || event.shiftKey || event.altKey) return;
  event.preventDefault();
  showPage(i);
}));
select.addEventListener('change', () => showPage(select.selectedIndex));
previous.addEventListener('click', () => showPage(page - 1));
next.addEventListener('click', () => showPage(page + 1));
document.querySelector('.text-link-book').addEventListener('click', () => { textVersion.open = true; });
window.addEventListener('hashchange', followAddress);
followAddress();
