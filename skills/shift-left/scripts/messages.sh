#!/bin/sh
# Prints the conversation from a Claude Code transcript, without tool calls and tool results.
#   sh messages.sh session.jsonl        both sides, Claude's replies cut to 600 characters
#   sh messages.sh session.jsonl user   the user's messages only
command -v jq >/dev/null || { echo "jq is not installed: https://jqlang.org/download/" >&2; exit 1; }
[ -f "$1" ] || { echo "No such transcript: $1" >&2; exit 1; }

jq -r --arg only "${2:-all}" 'def text:
  if type == "string" then .
  elif type == "array" then map(if .type == "text" then .text elif .type == "image" then "[image]" else empty end) | join("\n")
  else "" end;
def line($who; $body): if $body == "" then empty else "\(.timestamp) \($who): \($body)" end;

select(.isSidechain != true)
| if .type == "user" and .isMeta != true and .isCompactSummary != true and (.origin.kind // "human") == "human" then
    line("USER"; .message.content | text)
  elif .type == "attachment" and .attachment.type == "queued_command" and (.attachment.origin.kind // "human") == "human" then
    line("USER (while Claude was working)"; .attachment.prompt | text)
  elif .type == "assistant" and $only != "user" then
    line("CLAUDE"; .message.content | text | .[0:600])
  else empty end' "$1"
