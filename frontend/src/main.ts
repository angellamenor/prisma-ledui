import { mount } from 'svelte';
import './app.css';
import './lib/install.svelte'; // escucha el aviso de instalación desde el primer momento
import App from './App.svelte';

mount(App, { target: document.getElementById('app')! });
