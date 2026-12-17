/*
 * Vencord userplugin, built into Vesktop by ../vesktop.nix.
 *
 * Discord's web client briefly plays your own Go Live stream through a hidden,
 * *unmuted* <video> element (it grabs a frame, likely for the stream preview
 * thumbnail) when you start a stream and on every deafen/undeafen. On the
 * official client that stream has no audio track, but Vesktop adds its virtual
 * mic ("vencord-screen-share") to it, so you hear ~250 ms of your shared audio
 * again, ~480 ms late: a split-second "doubled" sound.
 *
 * Fix: any media element given a stream that carries Vesktop's screen-share
 * audio track is kept muted. Your own stream audio is never meant to play
 * locally; other people's streams, voice and sounds are untouched.
 */

import definePlugin from "@utils/types";

const SHARE_TRACK_LABEL = "vencord-screen-share";

const proto = HTMLMediaElement.prototype;
const srcObjectDesc = Object.getOwnPropertyDescriptor(proto, "srcObject")!;
const mutedDesc = Object.getOwnPropertyDescriptor(proto, "muted")!;
const forcedMuted = new WeakSet<HTMLMediaElement>();

function carriesOwnShare(value: unknown) {
    return value instanceof MediaStream && value.getAudioTracks().some(t => t.label === SHARE_TRACK_LABEL);
}

export default definePlugin({
    name: "MuteOwnStreamAudio",
    description: "Stops Discord from briefly playing your own stream's audio back to you (doubled audio on deafen/undeafen)",
    authors: [{ name: "local", id: 0n }],
    enabledByDefault: true,

    start() {
        Object.defineProperty(proto, "srcObject", {
            ...srcObjectDesc,
            set(this: HTMLMediaElement, value: MediaProvider | null) {
                if (carriesOwnShare(value)) {
                    forcedMuted.add(this);
                    mutedDesc.set!.call(this, true);
                } else {
                    forcedMuted.delete(this);
                }
                srcObjectDesc.set!.call(this, value);
            }
        });

        Object.defineProperty(proto, "muted", {
            ...mutedDesc,
            set(this: HTMLMediaElement, value: boolean) {
                if (!value && forcedMuted.has(this)) return;
                mutedDesc.set!.call(this, value);
            }
        });
    },

    stop() {
        Object.defineProperty(proto, "srcObject", srcObjectDesc);
        Object.defineProperty(proto, "muted", mutedDesc);
    }
});
