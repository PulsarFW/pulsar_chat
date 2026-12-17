export interface MessageAuthor {
	First?: string;
	Last?: string;
	SID?: number | string;
	Phone?: string | number;
	/** 911/311 anonymous-report variant, no First/Last/Phone present */
	Anonymous?: boolean;
	/** 911r/311r reply variant, set to the target's SID being replied to */
	Reply?: string | number;
	/** RTO sender's callsign */
	Callsign?: string | number;
}

export interface ChatMessage {
	// overwritten with the client's Date.now() on arrival, the server's os.time() is only used for initial dev-mock ordering
	time: number;
	/** free-form, server can send any string, unrecognized ones fall back to DEFAULT_MESSAGE_STYLE */
	type: string;
	message: string;
	author?: MessageAuthor;
}

export interface CommandParam {
	name: string;
	help: string;
}

export interface Suggestion {
	/** already includes the leading "/", sent that way by both client/cl_chat.lua and server/component.lua */
	name: string;
	help: string;
	params?: CommandParam[];
}
