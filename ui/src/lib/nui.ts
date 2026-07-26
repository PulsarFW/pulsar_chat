const RESOURCE_NAME = 'pulsar_chat';

async function send(event: string, data: unknown = {}): Promise<void> {
	if (import.meta.env.DEV) {
		window.dispatchEvent(new CustomEvent('nui:send', { detail: { event, data } }));
		return;
	}
	try {
		await fetch(`https://${RESOURCE_NAME}/${event}`, {
			method: 'post',
			headers: { 'Content-Type': 'application/json; charset=UTF-8' },
			body: JSON.stringify(data),
		});
	} catch {
		// Expected to fail outside the actual NUI browser
	}
}

export const Nui = {
	loaded: () => send('loaded'),
	// `data.mode` exists in the Lua contract for a channel concept never wired up on the UI side, not inventing one here
	submit: (message: string) => send('chatResult', { message }),
	cancel: () => send('chatResult', { cancelled: true }),
};
