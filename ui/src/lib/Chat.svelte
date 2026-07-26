<!-- root panel: message list + conditional input. shows immediately on open, lingers ~2.5s after close, peeks ~6s on a new message while hidden.
	the preview effect reads `hidden` via untrack() so it only re-runs on a new message, not whenever hidden itself changes -->
<script lang="ts">
	import { untrack } from 'svelte';
	import { slide } from 'svelte/transition';
	import { chatState } from './store/chat.svelte';
	import MessageList from './MessageList.svelte';
	import Input from './Input.svelte';
	import { HIDE_DELAY_MS, PEEK_DELAY_MS, SCROLL_STEP_PX } from '../config';

	let showing = $state(false);
	let previewing = $state(false);
	let listRef: MessageList = $state()!;

	$effect(() => {
		if (chatState.hidden) {
			const t = setTimeout(() => (showing = false), HIDE_DELAY_MS);
			return () => clearTimeout(t);
		}
		showing = true;
	});

	$effect(() => {
		void chatState.messages.length;
		if (!untrack(() => chatState.hidden)) return;
		previewing = true;
		const t = setTimeout(() => (previewing = false), PEEK_DELAY_MS);
		return () => clearTimeout(t);
	});
</script>

<div class="wrapper">
	{#if showing || previewing}
		<div transition:slide={{ duration: 150 }}>
			<MessageList bind:this={listRef} />
		</div>
	{/if}
	{#if chatState.inputting}
		<Input onScrollUp={() => listRef?.scrollBy(-SCROLL_STEP_PX)} onScrollDown={() => listRef?.scrollBy(SCROLL_STEP_PX)} />
	{/if}
</div>

<style>
	.wrapper {
		position: relative;
		width: 100%;
		height: 100%;
	}
</style>
