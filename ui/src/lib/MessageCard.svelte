<script lang="ts">
	import DOMPurify from 'dompurify';
	import type { ChatMessage } from './types';
	import { MESSAGE_STYLES, DEFAULT_MESSAGE_STYLE, DOMPURIFY_CONFIG } from '../config';

	let { message }: { message: ChatMessage } = $props();

	const style = $derived(MESSAGE_STYLES[message.type] ?? DEFAULT_MESSAGE_STYLE);
	const isEmergency = $derived(message.type === '911' || message.type === '311');
	const isOOC = $derived(message.type === 'ooc');
	const isRTO = $derived(message.type === 'rto');

	const sanitized = $derived(style.html ? DOMPurify.sanitize(message.message, DOMPURIFY_CONFIG) : '');

	const timeLabel = $derived(
		new Date(message.time).toLocaleTimeString(undefined, { hour: '2-digit', minute: '2-digit' }),
	);
</script>

<div class="card" style:border-left-color={style.color}>
	<div class="header">
		<span class="tag" style:color={style.color}>
			[{#if isEmergency && message.author?.Anonymous}{style.tag} Anonymous{:else if isEmergency && message.author?.Reply}{style.tag}r -&gt; {message.author.Reply}{:else if isRTO && message.author?.Callsign}{style.tag} {message.author.Callsign}{:else}{style.tag}{/if}]
		</span>

		{#if (isOOC || isRTO) && message.author}
			{message.author.First} {message.author.Last}
			<small>({message.author.SID})</small>
		{:else if isEmergency && message.author?.Anonymous}
			{#if message.author.SID}<small>({message.author.SID})</small>{/if}
		{:else if isEmergency && message.author?.Reply}
			{message.author.First} {message.author.Last}
			<small>({message.author.SID})</small>
		{:else if isEmergency && message.author}
			{message.author.First} {message.author.Last}
			<small>({message.author.SID} - {message.author.Phone})</small>
		{/if}

		<span class="time" title={new Date(message.time).toLocaleString()}>{timeLabel}</span>
	</div>

	{#if style.html}
		<div class="content">{@html sanitized}</div>
	{:else}
		<div class="content">{message.message}</div>
	{/if}
</div>

<style>
	.card {
		padding: 0.8vh 0.9vw;
		background: rgba(6, 6, 8, 0.85);
		border: var(--border-subtle);
		border-left-width: 2px;
		border-left-style: solid;
		border-radius: var(--radius);
		min-width: 12vw;
		max-width: 100%;
		width: fit-content;
	}

	.header {
		display: flex;
		align-items: baseline;
		gap: 0.3vw;
		padding-bottom: 0.4vh;
		margin-bottom: 0.4vh;
		border-bottom: var(--border-subtle);
		font-size: 0.95vmin;
		color: rgba(232, 232, 236, 0.75);
	}

	.tag {
		font-weight: 700;
		letter-spacing: 0.03em;
		flex-shrink: 0;
	}

	.header small {
		color: var(--color-text-muted);
		margin-left: 0.2vw;
	}

	.time {
		margin-left: auto;
		font-size: 0.8vmin;
		color: var(--color-text-muted);
		opacity: 0;
		transition: opacity 120ms ease;
		flex-shrink: 0;
	}

	.card:hover .time {
		opacity: 1;
	}

	.content {
		margin-left: 0.3vw;
		font-size: 1.05vmin;
		color: var(--color-text);
		line-height: 1.4;
		word-break: break-word;
		text-shadow: 0 1px 2px rgba(0, 0, 0, 0.6);
	}
</style>
