import { mount } from 'svelte';
import './app.css';
import './lib/install.svelte'; // escucha el aviso de instalación desde el primer momento
import App from './App.svelte';

// El QR de la sesión es una dirección web corta y normal (https://…/unirse), para que cualquier lector
// la reconozca como enlace. Aquí se traduce a la ruta interna del alumnado. También vale ?unirse (QR antiguos).
const ruta = location.pathname.replace(/\/+$/, '');
if (/\/unirse$/i.test(ruta)) history.replaceState(null, '', `${ruta.replace(/\/unirse$/i, '') || ''}/#/unirse`);
else if (new URLSearchParams(location.search).has('unirse')) history.replaceState(null, '', `${location.pathname}#/unirse`);

mount(App, { target: document.getElementById('app')! });
