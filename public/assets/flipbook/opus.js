'use strict'

import * as flipbook from './viewer.js'
import * as book from './book.js'

const SCALE = 0.8;
let flipbookCreated = false;
let flipbookOpened = false;

window.createFlipbook = function(pdfSrc) {
  const opts = {
    width: window.innerWidth * SCALE,
    height: window.innerHeight * SCALE,
  };

  flipbookOpened = true;
  if (!flipbookCreated) {
    flipbookCreated = true;
  } else {
    return;
  }

  const app = document.getElementById('flipbook-app');
  const toolbar = document.getElementById('flipbook-view-toolbar');
  const next = document.getElementById('flipbook-view-nav-next-page');
  const prev = document.getElementById('flipbook-view-nav-prev-page');

  const next_btn = document.getElementById('flipbook-view-toolbar-next-page');
  const prev_btn = document.getElementById('flipbook-view-toolbar-prev-page');

  const first_btn = document.getElementById('flipbook-view-toolbar-first-page');
  const last_btn = document.getElementById('flipbook-view-toolbar-last-page');

  const zoom_btn = document.getElementById('flipbook-view-toolbar-zoom');

  const current_page_number = document.getElementById('flipbook-view-toolbar-current-page');

  book.init(pdfSrc, (err, book) => {
    if(err) console.error(err)
    else flipbook.init(book, app, opts, (err, viewer) => {
      if(err) return console.error(err)

      window.addEventListener('resize', () => {
        const canvas = app.querySelector('canvas');
        const oldRatio = canvas.height / canvas.width;
        console.log(canvas.height, canvas.width);

        const new_width = window.innerWidth * SCALE;
        const new_height = window.innerHeight * SCALE;

        viewer.resize(new_width, new_height);
      });

      viewer.on('seen', (page) => { current_page_number.innerText = page; });

      next.onclick = next_btn.onclick = (evt) => { viewer.flip_forward(); evt.stopPropagation(); }
      prev.onclick = prev_btn.onclick = (evt) => { viewer.flip_back(); evt.stopPropagation(); }

      first_btn.addEventListener('click', (evt) => { viewer.flip_first(); evt.stopPropagation(); });
      last_btn.addEventListener('click', (evt) => { viewer.flip_last(); evt.stopPropagation(); });

      zoom_btn.addEventListener('click', (ev) => { viewer.zoom(); evt.stopPropagation(); });

      app.addEventListener('click', (ev) => { ev.stopPropagation(); });
      toolbar.addEventListener('click', (ev) => { ev.stopPropagation(); });

      document.addEventListener('keydown', (evt) => {
        if (flipbookOpened) {
          if (evt.key === 'ArrowLeft' || evt.key === 'ArrowUp') { viewer.flip_back(); evt.stopPropagation(); }
          if (evt.key === 'ArrowRight' || evt.key === 'ArrowDown') { viewer.flip_forward(); evt.stopPropagation(); }
          if (evt.key === 'Escape') { window.closeFlipbook(evt); evt.stopPropagation(); }
          if (evt.key === '+' || evt.key === 'z') { viewer.zoom(); evt.stopPropagation(); }
        }
      });
      app.firstElementChild.addEventListener('dblclick', () => viewer.zoom());
    })
  });
};

window.closeFlipbook = function(ev)
{
  flipbookOpened = false;
  ev.stopPropagation();

  document.getElementById('flipbook-view-background').classList.add('fade-out');
  document.getElementById('flipbook-view-wrapper').classList.add('fade-out');
};

/*--------------------------------------------------------*/

function removeAnimationClass(ev) {
  if (ev.animationName.startsWith('fade-in')) { ev.target.classList.remove('fade-in'); }
  if (ev.animationName.startsWith('fade-out')) { ev.target.classList.remove('fade-out'); ev.target.style.display = 'none'; }
}

document.addEventListener('DOMContentLoaded', () => {

  const view_wrapper = document.getElementById('flipbook-view-wrapper');
  view_wrapper.addEventListener('animationend', removeAnimationClass);

  const background = document.getElementById('flipbook-view-background');
  background.addEventListener('animationend', removeAnimationClass);

  document.getElementById('flipbook-view-trigger').addEventListener('click', async (evt) => {
    const pdf_src = evt.target.getAttribute('data-pdf-src');
    const response = await fetch(evt.target.getAttribute('data-meta-src'));
    const raw_imgs = await response.json();
    const page_imgs = raw_imgs.map((x) => { return document.location.origin + '/pages' + x; });

    document.getElementById('flipbook-view-toolbar-last-page-number').innerText = page_imgs.length;
    document.getElementById('flipbook-view-toolbar-download').firstElementChild.href = pdf_src;
	  console.log(pdf_src);
    console.log(document.getElementById('flipbook-view-toolbar-download').firstElementChild);

    createFlipbook(page_imgs);
    background.classList.toggle('fade-in');
    view_wrapper.classList.toggle('fade-in');

    background.style.display = 'block';
    view_wrapper.style.display = 'block';
  });

  view_wrapper.addEventListener('click', (ev) => { closeFlipbook(ev); });
  document.getElementById('flipbook-view-close').addEventListener('click', (ev) => { closeFlipbook(ev); });
  document.getElementById('flipbook-view-toolbar-close').addEventListener('click', (ev) => { closeFlipbook(ev); });
});
