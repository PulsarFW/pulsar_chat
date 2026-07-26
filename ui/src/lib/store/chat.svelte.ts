import type { ChatMessage, Suggestion } from '../types';

export const chatState = $state({
	hidden: true,
	inputting: false,
	messages: [] as ChatMessage[],
	suggestions: [] as Suggestion[],
	history: [] as string[],
});

// derived sorted-ascending view for display, copies before sorting instead of mutating the store array in place
export const sortedMessages = () => [...chatState.messages].sort((a, b) => a.time - b.time);

export function handleChatMessage(type: string, data: Record<string, unknown>) {
	switch (type) {
		case 'ON_OPEN':
			chatState.hidden = false;
			chatState.inputting = true;
			break;
		case 'ON_SCREEN_STATE_CHANGE': {
			chatState.hidden = data.shouldHide as boolean;
			if (data.inputting !== undefined) chatState.inputting = data.inputting as boolean;
			break;
		}
		case 'ON_CLEAR':
			chatState.messages = [];
			chatState.history = [];
			break;
		case 'ON_MESSAGE': {
			const message = data.message as ChatMessage | undefined;
			if (!message?.message) break;
			chatState.messages = [...chatState.messages, { ...message, time: Date.now() }];
			break;
		}
		case 'ON_SUGGESTION_ADD': {
			const suggestion = data.suggestion as Suggestion;
			chatState.suggestions = [...chatState.suggestions, suggestion];
			break;
		}
		case 'ON_SUGGESTION_REMOVE': {
			const name = data.name as string;
			chatState.suggestions = chatState.suggestions.filter((s) => s.name !== name);
			break;
		}
		case 'ON_COMMANDS_RESET':
			chatState.suggestions = [];
			break;
	}
}

export function pushHistory(message: string) {
	chatState.history = [message, ...chatState.history];
}
