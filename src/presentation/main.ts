import Reveal from 'reveal.js';
import 'reveal.js/reveal.css';
import 'reveal.js/theme/black.css';
import { slides } from '../slides';

async function start(): Promise<void> {
  const root = document.getElementById('presentation');
  const container = root?.querySelector<HTMLElement>('.slides');
  if (!root || !container) throw new Error('Presentasjonens rot-element mangler.');
  container.innerHTML = slides.join('');
  const deck = new Reveal(root, { hash: true, slideNumber: true });
  await deck.initialize();
  if (import.meta.hot) import.meta.hot.dispose(() => deck.destroy());
}

start().catch((error: unknown) => {
  console.error(error);
  const message = document.createElement('p');
  message.setAttribute('role', 'alert');
  message.textContent = 'Kunne ikke starte presentasjonen.';
  document.body.replaceChildren(message);
});
