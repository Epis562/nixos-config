/*
 * Vencord, a Discord client mod
 * Copyright (c) 2024 Vendicated and contributors
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import definePlugin from "@utils/types";

// The (un)deafening itself happens in native.ts, which runs the dispatch in
// the Discord window whenever Geometry Dash sends a command.
const Native = VencordNative.pluginHelpers.GDAutoDeafen as {
    startServer: () => void;
    stopServer: () => void;
};

export default definePlugin({
    name: "GDAutoDeafen",
    description: "Auto deafen/undeafen based on Geometry Dash signals",
    authors: [{ name: "snytex", id: 0n }],

    start() {
        try {
            Native.startServer();
            console.log("[GDAutoDeafen] Server started");
        } catch (err) {
            console.error("[GDAutoDeafen] Failed to start server:", err);
        }
    },

    stop() {
        try {
            Native.stopServer();
            console.log("[GDAutoDeafen] Server stopped");
        } catch (err) {
            console.error("[GDAutoDeafen] Failed to stop server:", err);
        }
    }
});
