import { mount } from 'svelte';
// Tipografía de rótulos de la campaña #Inclusiónerestú, empaquetada para funcionar sin conexión
import '@fontsource/londrina-solid/400.css';
import './app.css';
import './lib/install.svelte'; // escucha el aviso de instalación desde el primer momento
import App from './App.svelte';

mount(App, { target: document.getElementById('app')! });
