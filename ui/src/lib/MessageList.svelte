<script lang="ts">
	import { chatState, sortedMessages } from './store/chat.svelte';
	import MessageCard from './MessageCard.svelte';

	let container: HTMLDivElement = $state()!;
	let stickToBottom = $state(true);

	const messages = $derived(sortedMessages());

	$effect(() => {
		void chatState.messages.length;
		if (stickToBottom && container) container.scrollTop = container.scrollHeight;
	});

	function onScroll() {
		if (!container) return;
		const distanceFromBottom = container.scrollHeight - container.scrollTop - container.clientHeight;
		stickToBottom = distanceFromBottom < 40;
	}

	export function scrollBy(delta: number) {
		if (!container) return;
		container.scrollTop += delta;
		stickToBottom = false;
	}
</script>

<div class="list" bind:this={container} onscroll={onScroll}>
	{#each messages as msg, i (i)}
		<MessageCard message={msg} />
	{/each}
</div>

<style>
	.list {
		position: absolute;
		top: 25px;
		left: 25px;
		height: 25vh;
		width: 32vw;
		max-width: 560px;
		overflow-y: auto;
		display: flex;
		flex-wrap: wrap;
		align-content: flex-start;
		gap: 0.6vh 0.6vw;
		pointer-events: none;
	}
</style>
