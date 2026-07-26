<!-- only the first (top, always Tab-target) suggestion shows its param tokens, with whichever one the player is typing highlighted -->
<script lang="ts">
	import type { Suggestion } from './types';

	let {
		suggestion,
		isFirst = false,
		parameterIndex = -1,
	}: { suggestion: Suggestion; isFirst?: boolean; parameterIndex?: number } = $props();

	const showParams = $derived(isFirst && !!suggestion.params && suggestion.params.length > 0);

	const helpText = $derived(
		parameterIndex < 0 || !showParams
			? suggestion.help
			: suggestion.params![Math.min(parameterIndex, suggestion.params!.length - 1)].help,
	);
</script>

<div class="row">
	<span class="dot" class:active={parameterIndex < 0}></span>
	<div class="text">
		<div class="name-line">
			<span class="name" class:dim={parameterIndex >= 0}>{suggestion.name}</span>
			{#if showParams}
				{#each suggestion.params ?? [] as p, i (p.name)}
					<span class="param" class:active-param={parameterIndex === i}>[{p.name}]</span>
				{/each}
			{/if}
		</div>
		{#if helpText}<div class="help">{helpText}</div>{/if}
	</div>
</div>

<style>
	.row {
		display: flex;
		align-items: flex-start;
		gap: 0.6vw;
		padding: 0.7vh 0.9vw;
	}

	.dot {
		width: 5px;
		height: 5px;
		border-radius: 50%;
		background: rgba(232, 232, 236, 0.2);
		flex-shrink: 0;
		margin-top: 0.7vh;
	}

	.dot.active {
		background: var(--color-primary);
	}

	.text {
		flex: 1;
		min-width: 0;
	}

	.name-line {
		display: flex;
		align-items: baseline;
		flex-wrap: wrap;
		gap: 0.3vw;
	}

	.name {
		font-size: 1.05vmin;
		font-weight: 600;
		color: var(--color-text);
	}

	.name.dim {
		color: rgba(232, 232, 236, 0.45);
		font-weight: 400;
	}

	.param {
		font-size: 0.95vmin;
		color: rgba(232, 232, 236, 0.4);
	}

	.param.active-param {
		color: var(--color-primary-light);
	}

	.help {
		font-size: 0.9vmin;
		color: var(--color-text-muted);
		margin-top: 0.2vh;
	}
</style>
