/**
 * ustp-openwebui provider (USTP Open WebUI).
 *
 * Same vLLM models as the Bifrost provider, but through Open WebUI, which is reachable
 * worldwide (Bifrost only inside the USTP network). Static list: Open WebUI's /models
 * reports no limits, so keep these in sync with pi/models.json (bifrost) and opencode.json.
 * URL and key come from .zsh_secrets (OPENWEBUI_URL, OPENWEBUI_API_KEY).
 */

import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";

const cost = { input: 0, output: 0, cacheRead: 0, cacheWrite: 0 };

// Thinking levels the servers accept (reasoning_effort), measured by the USTP status page
// (info.ai.ustp.host). `null` hides a level; "none" is how the Qwens switch thinking off.
const alwaysOn = { off: null, minimal: null, low: "low", medium: "medium", high: "high" };
const lowMedium = { off: "none", minimal: null, low: "low", medium: "medium", high: null };
const compat = { supportsReasoningEffort: true, thinkingFormat: "openai" as const };

const models = [
	{ id: "vllm/GLM-5.3-Flash-NVFP4", name: "GLM-5.3-Flash-NVFP4", contextWindow: 1048576, maxTokens: 32768, reasoning: true, thinkingLevelMap: alwaysOn, compat },
	{ id: "vllm/Mistral-Large-4-1T-A52B-NVFP4", name: "Mistral-Large-4-1T-A52B-NVFP4", contextWindow: 262144, maxTokens: 32768, reasoning: true, thinkingLevelMap: alwaysOn, compat },
	{ id: "vllm/Qwen3.8-Flash-Next-NVFP4", name: "Qwen3.8-Flash-Next-NVFP4", contextWindow: 262144, maxTokens: 32768, reasoning: true, thinkingLevelMap: lowMedium, compat },
	{ id: "vllm/Qwen3.8-27B-FP8", name: "Qwen3.8-27B-FP8", contextWindow: 262144, maxTokens: 32768, reasoning: true, thinkingLevelMap: lowMedium, compat },
	{ id: "vllm/gemma-4-31B-it", name: "gemma-4-31B-it", contextWindow: 131072, maxTokens: 32768 },
].map((model) => ({ reasoning: false, input: ["text" as const, "image" as const], cost, ...model }));

export default function (pi: ExtensionAPI) {
	const baseUrl = process.env.OPENWEBUI_URL;
	if (!baseUrl) return; // unset in this shell (stale session or no .zsh_secrets): skip instead of failing startup
	pi.registerProvider("ustp-openwebui", {
		name: "USTP (Open WebUI)",
		baseUrl,
		apiKey: "$OPENWEBUI_API_KEY",
		api: "openai-completions",
		models,
	});
}
