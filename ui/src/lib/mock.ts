import { applyMessage } from './messages';

export function startMock(): void {
	setTimeout(() => {
		applyMessage('ON_OPEN', {});

		applyMessage('ON_SUGGESTION_ADD', { suggestion: { name: '/ooc', help: 'OOC Chat' } });
		applyMessage('ON_SUGGESTION_ADD', {
			suggestion: { name: '/ame', help: 'Anonymous /me', params: [{ name: 'text', help: 'What you are doing' }] },
		});
		applyMessage('ON_SUGGESTION_ADD', {
			suggestion: {
				name: '/911',
				help: 'Call emergency services',
				params: [
					{ name: 'location', help: 'Where are you?' },
					{ name: 'details', help: "What's happening?" },
				],
			},
		});

		const messages: [string, Record<string, unknown>][] = [
			['ooc', { message: 'anyone selling a sedan?', author: { First: 'John', Last: 'Doe', SID: 12 } }],
			['server', { message: 'Server restarting in <b>10 minutes</b>.' }],
			['911', { message: 'Robbery in progress at the bank!', author: { First: 'Jane', Last: 'Smith', SID: 4, Phone: '555-0102' } }],
			['911', { message: 'Shots fired downtown.', author: { Anonymous: true } }],
			['911', { message: 'Unit responding, ETA 2 minutes.', author: { First: 'Off.', Last: 'Rivera', SID: 9, Reply: 4 } }],
			['rto', { message: '10-8, show me available.', author: { First: 'Off.', Last: 'Rivera', SID: 9, Callsign: 421 } }],
			['311', { message: 'Need a tow near the docks.', author: { First: 'Max', Last: 'Payne', SID: 7, Phone: '555-0177' } }],
			['411', { message: 'BOLO: red sultan, plate ABC123.' }],
			['411A', { message: 'Cell block B lockdown lifted.' }],
			['dispatch', { message: '<b>Code 3</b> — all units respond.' }],
			['tests', { message: 'Ran 12 checks — all green.' }],
			['system', { message: 'Welcome to <b>Pulsar</b> roleplay.' }],
			['broadcast', { message: 'Community event starts in 1 hour!' }],
			['some_unrecognized_type', { message: 'Fallback path — still visible.' }],
		];

		messages.forEach(([type, data], i) => {
			setTimeout(() => {
				applyMessage('ON_MESSAGE', { message: { time: Date.now(), type, ...data } });
			}, i * 150);
		});
	}, 200);
}
