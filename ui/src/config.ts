/*
	Pulsar Chat content config.
	Server owners: for shared color/font tokens, edit theme.css instead. The hex values below are
	deliberately distinct per-type accent colors so dispatch/emergency types are told apart at a glance.
*/

export interface MessageStyle {
	tag: string;
	color: string;
	/** sanitized-HTML body vs plain-escaped text, a trust-boundary detail, not a visual choice */
	html: boolean;
}

// keyed by ON_MESSAGE's message.type, broadcast gets a first-class entry, DEFAULT_MESSAGE_STYLE below covers legacy typeless paths
export const MESSAGE_STYLES: Record<string, MessageStyle> = {
	rto: { tag: 'RTO', color: '#5b7ce0', html: false },
	ooc: { tag: 'OOC', color: 'rgba(232, 232, 236, 0.55)', html: false },
	server: { tag: 'SERVER', color: '#e5484d', html: true },
	'911': { tag: '911', color: '#5ba3e0', html: false },
	'311': { tag: '311', color: '#c274fc', html: false },
	'411': { tag: '411', color: '#81d455', html: false },
	'411A': { tag: '411-A', color: '#359fd4', html: false },
	dispatch: { tag: 'DISPATCH', color: '#cef048', html: true },
	tests: { tag: 'TEST RESULTS', color: '#b378de', html: true },
	system: { tag: 'SYSTEM', color: '#f0a848', html: true },
	broadcast: { tag: 'BROADCAST', color: '#8b5cf6', html: true },
};

export const DEFAULT_MESSAGE_STYLE: MessageStyle = {
	tag: 'MESSAGE',
	color: 'rgba(232, 232, 236, 0.4)',
	html: true,
};

export const DOMPURIFY_CONFIG = {
	ALLOWED_TAGS: ['b', 'i', 'em', 'strong', 'a', 'img', 'h1', 'h2', 'h3', 'h4', 'h5', 'h6', 'blockquote', 'pre', 'iframe', 'ol', 'ul', 'li', 'p', 'div', 'oembed', 'br'],
	ALLOWED_ATTR: ['href', 'target', 'rel', 'src', 'alt', 'height', 'width', 'frameborder', 'allow'],
};

// hide delay after the input closes, and how long a new message "peeks" the otherwise-faded chat box while hidden
export const HIDE_DELAY_MS = 2500;
export const PEEK_DELAY_MS = 6000;

export const SUGGESTION_LIMIT = 6;
export const SCROLL_STEP_PX = 100;
