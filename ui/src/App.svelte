<script lang="ts">
	import { onMount } from 'svelte';
	import { attachMessageListener } from './lib/messages';
	import { Nui } from './lib/nui';
	import Chat from './lib/Chat.svelte';

	onMount(() => {
		Nui.loaded();
		return attachMessageListener();
	});
</script>

<main>
	<Chat />
</main>

<style>
	main {
		position: relative;
		width: 100vw;
		height: 100vh;
		overflow: hidden;
	}
</style>
