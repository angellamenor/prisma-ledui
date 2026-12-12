import { mount } from 'svelte';
import './app.css';
import './lib/install.svelte'; // escucha el aviso de instalación desde el primer momento
import App from './App.svelte';

// El QR de la sesión es una dirección web normal (https://…/?unirse), para que la cámara del móvil
// la abra como enlace. Aquí se traduce a la ruta interna del alumnado.
if (new URLSearchParams(location.search).has('unirse')) history.replaceState(null, '', `${location.pathname}#/unirse`);

mount(App, { target: document.getElementById('app')! });
