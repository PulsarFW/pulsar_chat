<script lang="ts">
	import { chatState, pushHistory } from './store/chat.svelte';
	import { Nui } from './nui';
	import Icon from './Icon.svelte';
	import Suggestion from './Suggestion.svelte';
	import { SUGGESTION_LIMIT } from '../config';

	let { onScrollUp, onScrollDown }: { onScrollUp: () => void; onScrollDown: () => void } = $props();

	let value = $state('');
	let history = $state(0);
	let textarea: HTMLTextAreaElement = $state()!;

	const isCommand = $derived(value !== '' && value[0] === '/');

	const showSuggs = $derived(
		chatState.suggestions
			.filter((s) => s.name.startsWith(value.split(' ')[0]))
			.sort((a, b) => a.name.localeCompare(b.name))
			.slice(0, SUGGESTION_LIMIT),
	);

	// counts whitespace/quoted tokens to figure out which positional param is currently being typed
	const currentParamIndex = $derived((value.match(/(| )([^\s"]+|"([^"]*)"| $)/g)?.length ?? 2) - 2);

	$effect(() => {
		if (!chatState.hidden) textarea?.focus();
	});

	// only reacts to `history` itself changing (ArrowUp/Down), never to `value`, arrowing back down to 0 clears the draft
	$effect(() => {
		value = history > 0 ? (chatState.history[history - 1] ?? '') : '';
	});

	function submit() {
		pushHistory(value);
		Nui.submit(value);
		chatState.hidden = true;
		chatState.inputting = false;
		value = '';
		history = 0;
	}

	function cancel() {
		chatState.hidden = true;
		chatState.inputting = false;
		Nui.cancel();
		history = 0;
		value = '';
	}

	function onKeyDown(e: KeyboardEvent) {
		if (e.key === 'Enter') {
			e.preventDefault();
			if (value !== '') submit();
			else cancel();
		} else if (e.key === 'Tab') {
			e.preventDefault();
			if (isCommand && showSuggs.length > 0) value = `${showSuggs[0].name} `;
		} else if (e.key === 'Escape') {
			cancel();
		} else if (e.code === 'ArrowUp' && chatState.history.length > 0 && history + 1 <= chatState.history.length) {
			history += 1;
		} else if (e.code === 'ArrowDown' && chatState.history.length > 0 && history > 0) {
			history -= 1;
		} else if (e.code === 'PageDown') {
			onScrollDown();
		} else if (e.code === 'PageUp') {
			onScrollUp();
		}
	}

	function onBlur() {
		textarea?.focus();
	}
</script>

<div class="wrapper">
	<div class="input-row">
		<span class="prefix"><Icon name="paper-plane" size="0.95vmin" /></span>
		<textarea
			bind:this={textarea}
			bind:value
			rows="1"
			spellcheck="false"
			autocomplete="off"
			onkeydown={onKeyDown}
			onblur={onBlur}
		></textarea>
	</div>

	{#if isCommand}
		<div class="suggestions">
			{#if showSuggs.length > 0}
				{#each showSuggs as sugg, i (sugg.name)}
					<Suggestion suggestion={sugg} isFirst={i === 0} parameterIndex={currentParamIndex} />
				{/each}
			{:else}
				<div class="empty">No Matching Commands</div>
			{/if}
		</div>
	{/if}
</div>

<style>
	.wrapper {
		position: absolute;
		top: calc(25vh + 40px);
		left: 25px;
		width: 32vw;
		max-width: 560px;
		pointer-events: auto;
	}

	.input-row {
		display: flex;
		align-items: center;
		gap: 0.6vw;
		background: rgba(6, 6, 8, 0.95);
		border: var(--border-primary);
		border-radius: var(--radius);
		padding: 0.9vh 1vw;
	}

	.prefix {
		display: flex;
		color: var(--color-primary-light);
		flex-shrink: 0;
	}

	textarea {
		flex: 1;
		resize: none;
		background: transparent;
		border: none;
		color: var(--color-text);
		font-size: 1.15vmin;
		line-height: 1.5;
		padding: 0;
	}

	textarea:focus {
		outline: none;
	}

	.suggestions {
		margin-top: 0.5vh;
		background: rgba(6, 6, 8, 0.97);
		border: var(--border-subtle);
		border-radius: var(--radius);
		max-height: 26vh;
		overflow-y: auto;
	}

	.empty {
		padding: 1vh 1vw;
		font-size: 1vmin;
		color: var(--color-text-muted);
		text-align: center;
	}
</style>
