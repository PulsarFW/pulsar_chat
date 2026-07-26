<script lang="ts">
	import { faPaperPlane, type IconDefinition } from '@fortawesome/free-solid-svg-icons';

	const ICONS: Record<string, IconDefinition> = {
		'paper-plane': faPaperPlane,
	};

	let { name, size = '1em' }: { name: string; size?: string } = $props();

	const icon = $derived(ICONS[name] ?? faPaperPlane);
	const path = $derived(icon.icon[4] as string);
	const viewBox = $derived(`0 0 ${icon.icon[0]} ${icon.icon[1]}`);
</script>

<svg {viewBox} width={size} height={size} fill="currentColor" aria-hidden="true">
	<path d={path} />
</svg>
