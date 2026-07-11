/**
 * chat.js
 *
 * JavaScript for the Zotto chat interface.
 * Handles communication between the embedded HTMLViewer and WinChat.
 *
 * Communication with Xojo uses the built-in executeInXojo() function which
 * triggers the JavaScriptRequest event in the DesktopHTMLViewer.
 */

// ============================================================================
// DEBUG LOGGING
// ============================================================================

/**
 * Sends a log message to Xojo for debugging.
 * Use this instead of console.log to see output in Xojo's debug log.
 *
 * @param {string} level - Log level: 'info', 'warn', or 'error'.
 * @param {string} message - The message to log.
 */
function jsLog(level, message) {
  try {
    executeInXojo('jsLog', level, message);
  } catch (e) {
    // Can't log if executeInXojo itself fails.
  }
}

/**
 * Global error handler to catch any uncaught JavaScript errors.
 * Sends error details to Xojo for debugging.
 */
window.onerror = function(message, source, lineno, colno, error) {
  jsLog('error', 'Uncaught: ' + message + ' at ' + source + ':' + lineno + ':' + colno);
  return false;
};

// Log that inline JS is executing (before external scripts are checked).
jsLog('info', 'chat.js inline script executing');

// ============================================================================
// MESSAGE HANDLING
// ============================================================================

// History of sent messages for up/down arrow recall (oldest first).
var messageHistory = [];
// Current position in the history (-1 means not browsing history).
var historyIndex = -1;
// Stores the in-progress text when the user starts browsing history.
var pendingInput = '';

/**
 * Sends the current input message to WinChat.
 * Retrieves the text from the input field, validates it, and sends it to Xojo
 * via the built-in executeInXojo() function.
 * The input field is cleared after sending.
 */
function sendMessage() {
  var textarea = document.getElementById('input-field');
  var message = textarea.value.trim();

  // Don't send empty messages.
  if (message === '') {
    return;
  }

  // Add to history so the user can recall it with the up/down arrow keys.
  messageHistory.push(message);
  historyIndex = -1;
  pendingInput = '';

  // Send the message to Xojo via the built-in executeInXojo function.
  // This triggers the JavaScriptRequest event in WinChat.
  // Parameters: method name (string), followed by additional parameters.
  executeInXojo('sendMessage', message);

  // Clear the input field and reset its height.
  textarea.value = '';
  textarea.style.height = 'auto';

  // Keep focus on the input field for continued typing.
  textarea.focus();
}

/**
 * Stops the current streaming response.
 * Sends a request to Xojo to cancel the active stream connection.
 */
function stopStream() {
  executeInXojo('stopStream');
}

// ============================================================================
// EVENT HANDLERS
// ============================================================================

/**
 * Initialises event handlers when the DOM is ready.
 */
function initEventHandlers() {
  var textarea = document.getElementById('input-field');
  var sendButton = document.getElementById('send-button');

  // Handle Send/Stop button click.
  // The button toggles between Send and Stop modes based on streaming state.
  if (sendButton) {
    sendButton.addEventListener('click', function(e) {
      e.preventDefault();
      if (sendButton.classList.contains('stop-mode')) {
        stopStream();
      } else {
        sendMessage();
      }
    });
  }

  // Handle textarea input for auto-resize.
  if (textarea) {
    textarea.addEventListener('input', function() {
      // Reset height to auto to get the correct scrollHeight.
      this.style.height = 'auto';
      // Set height to scrollHeight, capped at 200px.
      this.style.height = Math.min(this.scrollHeight, 200) + 'px';
    });

    // Handle Enter key to send (Shift+Enter for newline).
    // Handle Up/Down arrows to cycle through sent message history.
    textarea.addEventListener('keydown', function(e) {
      if (e.key === 'Enter' && !e.shiftKey) {
        e.preventDefault();
        sendMessage();
      } else if (e.key === 'ArrowUp' && textarea.selectionStart === 0 && messageHistory.length > 0) {
        // Up arrow at the beginning of text: cycle backwards through history.
        e.preventDefault();
        if (historyIndex === -1) {
          // Entering history mode — save whatever the user was typing.
          pendingInput = textarea.value;
          historyIndex = messageHistory.length - 1;
        } else if (historyIndex > 0) {
          historyIndex--;
        }
        textarea.value = messageHistory[historyIndex];
        textarea.selectionStart = textarea.selectionEnd = 0;
        textarea.dispatchEvent(new Event('input'));
      } else if (e.key === 'ArrowDown' && textarea.selectionStart === textarea.value.length && historyIndex !== -1) {
        // Down arrow at the end of text: cycle forwards through history.
        e.preventDefault();
        if (historyIndex < messageHistory.length - 1) {
          historyIndex++;
          textarea.value = messageHistory[historyIndex];
          textarea.selectionStart = textarea.selectionEnd = textarea.value.length;
        } else {
          // Past the newest entry — restore the in-progress text.
          historyIndex = -1;
          textarea.value = pendingInput;
          textarea.selectionStart = textarea.selectionEnd = textarea.value.length;
        }
        textarea.dispatchEvent(new Event('input'));
      }
    });
  }

  // Handle scroll events to manage auto-scrolling during streaming.
  // Uses passive: true for better scroll performance.
  var main = document.getElementById('main-content');
  if (main) {
    main.addEventListener('scroll', handleScroll, { passive: true });
  }

  // Custom context menu handling.
  // We intercept the context menu to:
  // 1. Allow copying selected text
  // 2. Allow link operations (copy URL, open in browser)
  // 3. Prevent the default menu (which includes "Reload" that breaks the UI)
  document.addEventListener('contextmenu', function(e) {
    // Always prevent the default browser context menu.
    e.preventDefault();

    // Hide any existing custom context menus first.
    hideTextContextMenu();
    hideLinkContextMenu();

    // Check if right-clicking on a link.
    var linkElement = e.target.closest('a[href]');
    if (linkElement) {
      showLinkContextMenu(e.clientX, e.clientY, linkElement.href);
      return;
    }

    // Check if there's selected text.
    var selection = window.getSelection();
    if (selection && selection.toString().trim() !== '') {
      showTextContextMenu(e.clientX, e.clientY);
      return;
    }

    // Otherwise, no context menu is shown (prevents "Reload" option).
  });
}

// ============================================================================
// XOJO CALLABLE API
// ============================================================================
// These functions are called from Xojo via ExecuteJavaScript.

// Track the current streaming message element.
var currentStreamingMessage = null;
var currentThinkingBlock = null;
var isThinkingExpanded = false;

// Whether thinking blocks should be expanded by default (set by Xojo).
var expandThinkingDefault = false;

// Whether tool call blocks should be expanded by default (set by Xojo).
var expandToolCallsDefault = false;

// Whether copied messages should preserve their original Markdown source.
var copyResponsesAsMarkdown = false;

// Track raw content during streaming for markdown rendering.
var streamingRawContent = '';
var streamingRawThinking = '';

// Configure marked.js for rendering markdown.
if (typeof marked !== 'undefined') {
  jsLog('info', 'marked.js loaded successfully, version: ' + (marked.version || 'unknown'));
  marked.setOptions({
    breaks: true,       // Convert line breaks to <br>.
    gfm: true,          // Enable GitHub Flavoured Markdown.
    headerIds: false,   // Don't add IDs to headers.
    mangle: false       // Don't escape autolinked emails.
  });
} else {
  jsLog('error', 'marked.js NOT loaded - typeof marked = ' + typeof marked);
}

// Check Prism.js loaded for syntax highlighting.
if (typeof Prism !== 'undefined') {
  jsLog('info', 'Prism.js loaded successfully');
} else {
  jsLog('error', 'Prism.js NOT loaded - typeof Prism = ' + typeof Prism);
}

// Track whether auto-scroll is enabled.
// Auto-scroll is disabled when the user manually scrolls up during streaming.
var autoScrollEnabled = true;

// Track the last scroll position to detect scroll direction.
var lastScrollTop = 0;

// Track whether the user has intentionally scrolled up during this stream.
// This flag is only reset when a new streaming message starts.
var userScrolledUp = false;

// Threshold in pixels - if user is within this distance of the bottom,
// we consider them "at the bottom" and will auto-scroll.
var AUTO_SCROLL_THRESHOLD = 100;

/**
 * Appends a user message to the conversation.
 * Called from Xojo after a message is sent.
 *
 * @param {string} message - The message text to display.
 * @param {string} timestamp - The timestamp string to display.
 */
function appendUserMessage(message, timestamp) {
  var conversation = document.getElementById('conversation');
  if (!conversation) return;

  var messageDiv = document.createElement('div');
  messageDiv.className = 'message';
  messageDiv.rawContent = message;
  messageDiv.innerHTML =
    '<div class="message-header">' +
      '<span class="message-role user">you</span>' +
      '<span class="message-timestamp">' + escapeHtml(timestamp) + '</span>' +
      createCopyButtonHtml() +
    '</div>' +
    '<div class="message-content">' + escapeHtml(message).replace(/\n/g, '<br>') + '</div>';

  conversation.appendChild(messageDiv);

  // Reset scroll tracking when user sends a new message.
  // This ensures the assistant's response will auto-scroll.
  userScrolledUp = false;
  autoScrollEnabled = true;

  // Always scroll to bottom when user sends a message.
  scrollToBottom(true);
}

/**
 * Shows a transient system notice in the conversation.
 * System notices are displayed but not saved to the conversation history.
 * Used for slash command feedback, errors, and informational messages.
 *
 * @param {string} message - The notice text to display.
 */
function showSystemNotice(message) {
  var conversation = document.getElementById('conversation');
  if (!conversation) return;

  var noticeDiv = document.createElement('div');
  noticeDiv.className = 'system-notice';

  // Convert newlines to <br> for multi-line messages.
  var formattedMessage = escapeHtml(message).replace(/\n/g, '<br>');

  noticeDiv.innerHTML =
    '<div class="system-notice-icon">' +
      '<svg width="14" height="14" viewBox="0 0 16 16" fill="currentColor">' +
        '<path d="M8 1a7 7 0 1 0 0 14A7 7 0 0 0 8 1zm0 12.5a.75.75 0 1 1 0-1.5.75.75 0 0 1 0 1.5zM8 4a.75.75 0 0 1 .75.75v4.5a.75.75 0 0 1-1.5 0v-4.5A.75.75 0 0 1 8 4z"/>' +
      '</svg>' +
    '</div>' +
    '<div class="system-notice-content">' + formattedMessage + '</div>';

  conversation.appendChild(noticeDiv);

  // Scroll to show the notice.
  scrollToBottom(true);
}

/**
 * Appends an assistant message to the conversation (non-streaming).
 * Called from Xojo when the LLM responds. Renders markdown in the message.
 *
 * @param {string} message - The message text to display (may contain markdown).
 * @param {string} timestamp - The timestamp string to display.
 * @param {string} modelName - The name of the model that generated this response.
 */
function appendAssistantMessage(message, timestamp, modelName) {
  var conversation = document.getElementById('conversation');
  if (!conversation) return;

  // Use the model name if provided, otherwise fall back to 'assistant'.
  var displayName = modelName && modelName.trim() !== '' ? modelName : 'assistant';

  var messageDiv = document.createElement('div');
  messageDiv.className = 'message';
  messageDiv.rawContent = message;
  messageDiv.innerHTML =
    '<div class="message-header">' +
      '<span class="message-role assistant">' + escapeHtml(displayName) + '</span>' +
      '<span class="message-timestamp">' + escapeHtml(timestamp) + '</span>' +
      createCopyButtonHtml() +
    '</div>' +
    '<div class="message-content">' + renderMarkdown(message) + '</div>';

  conversation.appendChild(messageDiv);

  // Apply syntax highlighting to code blocks.
  highlightCode(messageDiv);

  // Force scroll to show the new message.
  scrollToBottom(true);
}

// ============================================================================
// STREAMING API
// ============================================================================
// Functions for handling streaming responses from the LLM.

/**
 * Starts a new assistant message for streaming.
 * Creates the message element and prepares it for receiving chunks.
 *
 * @param {string} timestamp - The timestamp string to display.
 * @param {string} modelName - The name of the model generating this response.
 */
function startAssistantMessage(timestamp, modelName) {
  var conversation = document.getElementById('conversation');
  if (!conversation) return;

  // Reset any previous streaming state.
  currentThinkingBlock = null;
  isThinkingExpanded = false;

  // Reset raw content tracking for markdown rendering.
  streamingRawContent = '';
  streamingRawThinking = '';

  // Only reset auto-scroll if user hasn't scrolled up during this response chain.
  // This allows tool call chains to respect the user's scroll position.
  // The flags are reset when the user sends a new message (in appendUserMessage).
  if (!userScrolledUp) {
    autoScrollEnabled = true;
  }
  var main = document.getElementById('main-content');
  if (main) {
    lastScrollTop = main.scrollTop;
  }

  // Use the model name if provided, otherwise fall back to 'assistant'.
  var displayName = modelName && modelName.trim() !== '' ? modelName : 'assistant';

  // Create the message container.
  var messageDiv = document.createElement('div');
  messageDiv.className = 'message streaming';
  messageDiv.rawContent = '';
  messageDiv.innerHTML =
    '<div class="message-header">' +
      '<span class="message-role assistant">' + escapeHtml(displayName) + '</span>' +
      '<span class="message-timestamp">' + escapeHtml(timestamp) + '</span>' +
      createCopyButtonHtml() +
    '</div>' +
    '<div class="message-content"></div>';

  conversation.appendChild(messageDiv);
  currentStreamingMessage = messageDiv;

  // Scroll to show the new streaming message, but respect user's scroll position.
  // If user has scrolled up during this response chain, don't force scroll.
  scrollToBottom(!userScrolledUp);
}

/**
 * Appends a content chunk to the current streaming assistant message.
 * Renders markdown in real-time as chunks arrive.
 *
 * @param {string} chunk - The text chunk to append.
 */
function appendToAssistantMessage(chunk) {
  if (!currentStreamingMessage) return;

  // Accumulate raw content and render markdown on each chunk.
  streamingRawContent += chunk;
  currentStreamingMessage.rawContent = streamingRawContent;

  var contentDiv = currentStreamingMessage.querySelector('.message-content');
  if (contentDiv) {
    // Render the full accumulated content as markdown.
    contentDiv.innerHTML = renderMarkdown(streamingRawContent);
    scrollToBottom();
  }
}

/**
 * Finalises the current streaming assistant message.
 * Renders the accumulated content as markdown and clears streaming state.
 */
function finalizeAssistantMessage() {
  if (currentStreamingMessage) {
    // Render the accumulated content as markdown.
    var contentDiv = currentStreamingMessage.querySelector('.message-content');
    if (contentDiv && streamingRawContent) {
      contentDiv.innerHTML = renderMarkdown(streamingRawContent);
    }

    // Render thinking content as markdown if present.
    if (currentThinkingBlock && streamingRawThinking) {
      currentThinkingBlock.innerHTML = renderMarkdown(streamingRawThinking);
    }

    // Apply syntax highlighting to code blocks in the finalised message.
    highlightCode(currentStreamingMessage);

    currentStreamingMessage.classList.remove('streaming');
    currentStreamingMessage = null;
    currentThinkingBlock = null;

    // Clear raw content trackers.
    streamingRawContent = '';
    streamingRawThinking = '';

    // Note: We don't reset userScrolledUp here because there may be more
    // messages coming (e.g., after a tool call). It's only reset when the
    // user sends a new message (in appendUserMessage).
  }
}

/**
 * Starts a thinking block inside the current streaming message.
 * The thinking block is collapsible and its initial state is determined
 * by the expandThinkingDefault preference.
 */
function startThinkingBlock() {
  if (!currentStreamingMessage) return;

  // Insert the thinking block before the message content.
  var contentDiv = currentStreamingMessage.querySelector('.message-content');
  if (!contentDiv) return;

  // Create the collapsible thinking block.
  var thinkingDetails = document.createElement('details');
  thinkingDetails.className = 'thinking-block';

  // Set the open state based on user preference.
  if (expandThinkingDefault) {
    thinkingDetails.setAttribute('open', '');
  }

  var thinkingSummary = document.createElement('summary');
  thinkingSummary.className = 'thinking-header';
  thinkingSummary.textContent = 'Thinking';

  var thinkingContent = document.createElement('div');
  thinkingContent.className = 'thinking-content';

  thinkingDetails.appendChild(thinkingSummary);
  thinkingDetails.appendChild(thinkingContent);

  // Insert before the content div.
  currentStreamingMessage.insertBefore(thinkingDetails, contentDiv);
  currentThinkingBlock = thinkingContent;
  scrollToBottom();
}

/**
 * Appends a chunk to the current thinking block.
 * Creates the thinking block if it doesn't exist.
 * Renders markdown in real-time as chunks arrive.
 *
 * @param {string} chunk - The thinking text chunk to append.
 */
function appendToThinkingBlock(chunk) {
  // Create the thinking block if it doesn't exist yet.
  if (!currentThinkingBlock) {
    startThinkingBlock();
  }

  // Accumulate raw content and render markdown on each chunk.
  streamingRawThinking += chunk;

  if (currentThinkingBlock) {
    // Render the full accumulated thinking content as markdown.
    currentThinkingBlock.innerHTML = renderMarkdown(streamingRawThinking);
    scrollToBottom();
  }
}

/**
 * Appends a tool call block to the current streaming message.
 * Shows the tool name, parameters, and optionally status/result.
 * The block's initial expanded state is determined by expandToolCallsDefault.
 *
 * @param {string} toolCallId - The unique ID for this tool call (from the LLM).
 * @param {string} toolName - The name of the tool being called.
 * @param {string} parameters - JSON string of the tool parameters.
 * @param {string} status - The status of the tool call (e.g., "running", "completed", "error").
 */
function appendToolCallBlock(toolCallId, toolName, parameters, status) {
  if (!currentStreamingMessage) return;

  var contentDiv = currentStreamingMessage.querySelector('.message-content');
  if (!contentDiv) return;

  // Create the tool call block.
  var toolDetails = document.createElement('details');
  toolDetails.className = 'tool-block';
  toolDetails.id = 'tool-' + toolCallId;

  // Set the open state based on user preference.
  if (expandToolCallsDefault) {
    toolDetails.setAttribute('open', '');
  }

  var toolSummary = document.createElement('summary');
  toolSummary.className = 'tool-header';
  toolSummary.innerHTML =
    '<span class="tool-name">' + escapeHtml(toolName) + '</span>' +
    '<span class="tool-status">' + escapeHtml(status) + '</span>';

  var toolContent = document.createElement('div');
  toolContent.className = 'tool-content';

  // Parse and display parameters.
  try {
    var params = JSON.parse(parameters);
    for (var key in params) {
      if (params.hasOwnProperty(key)) {
        var paramDiv = document.createElement('div');
        paramDiv.className = 'tool-param';
        paramDiv.innerHTML =
          '<span class="tool-param-name">' + escapeHtml(key) + '</span>' +
          '<span class="tool-param-value">' + escapeHtml(String(params[key])) + '</span>';
        toolContent.appendChild(paramDiv);
      }
    }
  } catch (e) {
    // If parsing fails, show raw parameters.
    toolContent.innerHTML = '<div class="tool-param">' + escapeHtml(parameters) + '</div>';
  }

  toolDetails.appendChild(toolSummary);
  toolDetails.appendChild(toolContent);

  // Insert after the content text (tool calls should appear after the model's explanation).
  contentDiv.parentNode.insertBefore(toolDetails, contentDiv.nextSibling);
  scrollToBottom();

  // Return the ID so Xojo can update this block later.
  return toolDetails.id;
}

/**
 * Updates an existing tool call block with a result.
 *
 * @param {string} toolCallId - The tool call ID (same ID passed to appendToolCallBlock).
 * @param {string} result - The result text from the tool.
 * @param {string} status - The new status (e.g., "completed", "error").
 */
function updateToolCallResult(toolCallId, result, status) {
  var toolBlock = document.getElementById('tool-' + toolCallId);
  if (!toolBlock) return;

  // Update status.
  var statusSpan = toolBlock.querySelector('.tool-status');
  if (statusSpan) {
    statusSpan.textContent = status;
    statusSpan.className = 'tool-status ' + status;
  }

  // Add result section.
  var toolContent = toolBlock.querySelector('.tool-content');
  if (toolContent) {
    var resultDiv = document.createElement('div');
    resultDiv.className = 'tool-result';
    resultDiv.innerHTML =
      '<div class="tool-result-label">Result</div>' +
      '<div class="tool-result-content">' + escapeHtml(result) + '</div>';
    toolContent.appendChild(resultDiv);
  }

  scrollToBottom();
}

/**
 * Shows an error message in the conversation.
 * Always creates a visible error block, regardless of streaming state.
 *
 * @param {string} errorMessage - The error message to display.
 */
function showStreamError(errorMessage) {
  var conversation = document.getElementById('conversation');
  if (!conversation) return;

  // If we have a streaming message, finalize it first.
  if (currentStreamingMessage) {
    finalizeAssistantMessage();
  }

  // Always create a standalone error message for visibility.
  var errorDiv = document.createElement('div');
  errorDiv.className = 'message error';
  errorDiv.innerHTML =
    '<div class="message-content">' +
      '<div class="error-message">' + escapeHtml(errorMessage) + '</div>' +
    '</div>';
  conversation.appendChild(errorDiv);

  // Force scroll to ensure error is visible.
  scrollToBottom(true);
}

/**
 * Shows a message indicating the stream was stopped by the user.
 */
function showStreamStopped() {
  if (currentStreamingMessage) {
    var contentDiv = currentStreamingMessage.querySelector('.message-content');
    if (contentDiv) {
      contentDiv.innerHTML += '<div class="stream-stopped">[Response stopped]</div>';
    }
    finalizeAssistantMessage();
  }
  scrollToBottom();
}

/**
 * Clears all messages from the conversation.
 * Called from Xojo when starting a new conversation.
 */
function clearConversation() {
  var conversation = document.getElementById('conversation');
  if (conversation) {
    conversation.innerHTML = '';
  }
  // Also hide the project mismatch banner.
  hideProjectMismatchBanner();
}

/**
 * Sets the enabled state of the input area.
 * Called from Xojo to disable input while waiting for a response.
 * When disabled (streaming), the Send button transforms into a Stop button.
 *
 * @param {boolean} enabled - Whether the input should be enabled.
 */
// Track whether input/interaction is enabled (disabled during streaming).
var inputEnabled = true;

function setInputEnabled(enabled) {
  inputEnabled = enabled;

  var textarea = document.getElementById('input-field');
  var sendButton = document.getElementById('send-button');
  var ideStatus = document.getElementById('ide-status');
  var searchInput = document.getElementById('search-input');

  if (textarea) {
    textarea.disabled = !enabled;
  }

  if (sendButton) {
    if (enabled) {
      // Restore to Send mode.
      sendButton.classList.remove('stop-mode');
      sendButton.classList.remove('disconnected-mode');
      sendButton.textContent = 'Send';
      sendButton.title = 'Send message';
      sendButton.disabled = false;
    } else {
      // Switch to Stop mode - button remains clickable.
      sendButton.classList.remove('disconnected-mode');
      sendButton.classList.add('stop-mode');
      sendButton.textContent = 'Stop';
      sendButton.title = 'Stop generating';
      sendButton.disabled = false;
    }
  }

  // Disable IDE status click during streaming.
  if (ideStatus) {
    if (enabled) {
      ideStatus.classList.remove('disabled');
    } else {
      ideStatus.classList.add('disabled');
      // Also hide the popup if it's open.
      hideIDEProjectsPopup();
    }
  }

  // Disable search input during streaming.
  if (searchInput) {
    searchInput.disabled = !enabled;
  }
}

/**
 * Sets the placeholder text for the input field.
 *
 * @param {string} placeholder - The placeholder text to display.
 */
function setInputPlaceholder(placeholder) {
  var textarea = document.getElementById('input-field');
  if (textarea) {
    textarea.placeholder = placeholder;
  }
}

/**
 * Sets the disconnected state of the input area.
 * Called from Xojo when provider connection fails.
 * Shows "Disconnected" on the button instead of "Stop".
 *
 * @param {boolean} disconnected - Whether the provider is disconnected.
 */
function setDisconnectedMode(disconnected) {
  var textarea = document.getElementById('input-field');
  var sendButton = document.getElementById('send-button');
  var ideStatus = document.getElementById('ide-status');

  if (textarea) {
    textarea.disabled = disconnected;
  }

  if (sendButton) {
    if (disconnected) {
      // Switch to disconnected mode.
      sendButton.classList.remove('stop-mode');
      sendButton.classList.add('disconnected-mode');
      sendButton.textContent = 'Disconnected';
      sendButton.title = 'Provider not connected';
      sendButton.disabled = true;
    } else {
      // Restore to Send mode.
      sendButton.classList.remove('disconnected-mode');
      sendButton.textContent = 'Send';
      sendButton.title = 'Send message';
      sendButton.disabled = false;
    }
  }

  // Disable IDE status click when disconnected.
  if (ideStatus) {
    if (disconnected) {
      ideStatus.classList.add('disabled');
      hideIDEProjectsPopup();
    } else {
      ideStatus.classList.remove('disabled');
    }
  }
}

// ============================================================================
// UTILITY FUNCTIONS
// ============================================================================

/**
 * Escapes HTML special characters to prevent XSS.
 *
 * @param {string} text - The text to escape.
 * @returns {string} The escaped text.
 */
function escapeHtml(text) {
  var div = document.createElement('div');
  div.textContent = text;
  return div.innerHTML;
}

/**
 * Creates the HTML for a copy button with a clipboard icon.
 *
 * @returns {string} The HTML string for the copy button.
 */
function createCopyButtonHtml() {
  var tooltip = copyResponsesAsMarkdown
    ? 'Copy as Markdown'
    : 'Copy as plain text';

  return '<button class="copy-message-btn" title="' + tooltip + '" onclick="copyMessageContent(this)">' +
    '<svg width="14" height="14" viewBox="0 0 16 16" fill="currentColor">' +
      '<path d="M4 2a2 2 0 0 1 2-2h8a2 2 0 0 1 2 2v8a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2V2zm2-1a1 1 0 0 0-1 1v8a1 1 0 0 0 1 1h8a1 1 0 0 0 1-1V2a1 1 0 0 0-1-1H6z"/>' +
      '<path d="M2 5a1 1 0 0 0-1 1v8a1 1 0 0 0 1 1h8a1 1 0 0 0 1-1v-1h1v1a2 2 0 0 1-2 2H2a2 2 0 0 1-2-2V6a2 2 0 0 1 2-2h1v1H2z"/>' +
    '</svg>' +
  '</button>';
}

/**
 * Copies the content of a message to the clipboard.
 * The button changes to a checkmark icon briefly to indicate success.
 *
 * @param {HTMLElement} button - The copy button that was clicked.
 */
function copyMessageContent(button) {
  // Find the message container.
  var messageDiv = button.closest('.message');
  if (!messageDiv) return;

  // Get the message content div.
  var contentDiv = messageDiv.querySelector('.message-content');
  if (!contentDiv) return;

  // Use the original Markdown when enabled. Otherwise copy the rendered plain text.
  var textContent;

  if (copyResponsesAsMarkdown && messageDiv.rawContent != null) {
    textContent = messageDiv.rawContent;
  } else {
    textContent = contentDiv.textContent || contentDiv.innerText || '';
  }

  // Log clipboard attempt for debugging.
  jsLog('info', 'Attempting clipboard write, content length: ' + textContent.length);

  /**
   * Shows the success state on the copy button.
   */
  function showCopySuccess() {
    // Show success state.
    button.classList.add('copied');

    // Change to checkmark icon.
    button.innerHTML =
      '<svg width="14" height="14" viewBox="0 0 16 16" fill="currentColor">' +
        '<path d="M13.854 3.646a.5.5 0 0 1 0 .708l-7 7a.5.5 0 0 1-.708 0l-3.5-3.5a.5.5 0 1 1 .708-.708L6.5 10.293l6.646-6.647a.5.5 0 0 1 .708 0z"/>' +
      '</svg>';

    // Reset after 1.5 seconds.
    setTimeout(function() {
      button.classList.remove('copied');
      button.innerHTML =
        '<svg width="14" height="14" viewBox="0 0 16 16" fill="currentColor">' +
          '<path d="M4 2a2 2 0 0 1 2-2h8a2 2 0 0 1 2 2v8a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2V2zm2-1a1 1 0 0 0-1 1v8a1 1 0 0 0 1 1h8a1 1 0 0 0 1-1V2a1 1 0 0 0-1-1H6z"/>' +
          '<path d="M2 5a1 1 0 0 0-1 1v8a1 1 0 0 0 1 1h8a1 1 0 0 0 1-1v-1h1v1a2 2 0 0 1-2 2H2a2 2 0 0 1-2-2V6a2 2 0 0 1 2-2h1v1H2z"/>' +
        '</svg>';
    }, 1500);
  }

  // Check if clipboard API is available (requires secure context).
  if (navigator.clipboard) {
    // Use the modern clipboard API (works on macOS).
    navigator.clipboard.writeText(textContent).then(function() {
      jsLog('info', 'Clipboard write succeeded (navigator.clipboard)');
      showCopySuccess();
    }).catch(function(err) {
      jsLog('error', 'Clipboard write failed: ' + (err.message || err));
    });
  } else {
    // Fall back to Xojo's native clipboard (for Windows WebView2).
    jsLog('info', 'Using Xojo clipboard fallback');
    try {
      executeInXojo('copyToClipboard', textContent);
      showCopySuccess();
    } catch (e) {
      jsLog('error', 'Xojo clipboard fallback failed: ' + (e.message || e));
    }
  }
}

/**
 * Renders markdown text to HTML using marked.js.
 * Falls back to escaped HTML if marked is not available.
 *
 * @param {string} text - The raw markdown text to render.
 * @returns {string} The rendered HTML.
 */
function renderMarkdown(text) {
  if (typeof marked !== 'undefined' && text) {
    try {
      return marked.parse(text);
    } catch (e) {
      // Fallback to escaped HTML on error.
      return escapeHtml(text);
    }
  }
  return escapeHtml(text);
}

/**
 * Applies syntax highlighting to code blocks using Prism.js.
 * Can optionally target a specific container element.
 *
 * @param {HTMLElement} [container] - Optional container to highlight within.
 *                                    If not provided, highlights all code on page.
 */
function highlightCode(container) {
  if (typeof Prism !== 'undefined') {
    try {
      if (container) {
        // Highlight only within the specified container.
        Prism.highlightAllUnder(container);
      } else {
        // Highlight all code blocks on the page.
        Prism.highlightAll();
      }
    } catch (e) {
      // Silently fail if highlighting errors.
      console.warn('Prism highlighting failed:', e);
    }
  }
}

/**
 * Checks if the user is currently scrolled near the bottom of the main content.
 *
 * @returns {boolean} True if within AUTO_SCROLL_THRESHOLD pixels of bottom.
 */
function isNearBottom() {
  var main = document.getElementById('main-content');
  if (!main) return true;

  // Distance from current scroll position to the bottom.
  var distanceFromBottom = main.scrollHeight - main.scrollTop - main.clientHeight;

  return distanceFromBottom <= AUTO_SCROLL_THRESHOLD;
}

/**
 * Scrolls the conversation to the bottom.
 * Only scrolls if auto-scroll is enabled (user hasn't scrolled up manually).
 * Called after appending new messages.
 *
 * @param {boolean} force - If true, scrolls regardless of autoScrollEnabled.
 */
function scrollToBottom(force) {
  if (force || autoScrollEnabled) {
    var main = document.getElementById('main-content');
    if (main) {
      main.scrollTop = main.scrollHeight;
    }
    // Ensure auto-scroll stays enabled when we force scroll.
    if (force) {
      autoScrollEnabled = true;
    }
  }
}

/**
 * Handles scroll events to detect when the user manually scrolls.
 * Disables auto-scroll when user scrolls up, re-enables only when they
 * scroll back to the bottom.
 *
 * This tracks scroll behavior even between messages (e.g., while a tool
 * is executing) so that the user's scroll position is respected throughout
 * the entire response chain.
 */
function handleScroll() {
  var main = document.getElementById('main-content');
  if (!main) return;

  var currentScrollTop = main.scrollTop;

  // Detect if user scrolled UP (their action, not programmatic scroll down).
  // We check if scroll position decreased, which indicates upward scroll.
  // This is tracked even when not actively streaming, so scrolling while
  // waiting for a tool to execute is still detected.
  if (currentScrollTop < lastScrollTop) {
    // User scrolled up - disable auto-scroll.
    userScrolledUp = true;
    autoScrollEnabled = false;
  } else if (userScrolledUp && isNearBottom()) {
    // User previously scrolled up but has now scrolled back to the bottom.
    // Re-enable auto-scroll.
    userScrolledUp = false;
    autoScrollEnabled = true;
  }

  lastScrollTop = currentScrollTop;
}

/**
 * Sets whether thinking blocks should be expanded by default.
 * Called from Xojo when the chat window loads to apply the user's preference.
 *
 * @param {boolean} expand - True to expand thinking blocks by default, false to collapse.
 */
function setExpandThinkingDefault(expand) {
  expandThinkingDefault = expand;
}

/**
 * Sets whether tool call blocks should be expanded by default.
 * Called from Xojo when the chat window loads to apply the user's preference.
 *
 * @param {boolean} expand - True to expand tool call blocks by default, false to collapse.
 */
function setExpandToolCallsDefault(expand) {
  expandToolCallsDefault = expand;
}

/**
 * Sets whether responses should be copied as their original Markdown source.
 * Called from Xojo when the chat window loads to apply the user's preference.
 *
 * @param {boolean} enabled - True to copy Markdown, false to copy plain text.
 */
function setCopyResponsesAsMarkdown(enabled) {
  copyResponsesAsMarkdown = enabled;

  var tooltip = enabled
    ? 'Copy as Markdown'
    : 'Copy as plain text';

  var buttons = document.querySelectorAll('.copy-message-btn');

  for (var i = 0; i < buttons.length; i++) {
    buttons[i].title = tooltip;
  }
}

// ============================================================================
// THEME MANAGEMENT
// ============================================================================

/**
 * Updates CSS custom properties (theme colors) dynamically.
 * Called from Xojo when the user changes theme settings.
 * This allows live preview of theme changes without reloading the page.
 *
 * @param {Object} cssVars - An object mapping CSS variable names to their values.
 *                          Example: { '--bg-primary': '#1a1a1a', '--accent': '#7aa2f7' }
 */
function updateThemeColors(cssVars) {
  var root = document.documentElement;
  for (var key in cssVars) {
    if (cssVars.hasOwnProperty(key)) {
      root.style.setProperty(key, cssVars[key]);
    }
  }
}

// ============================================================================
// TOKEN USAGE DISPLAY
// ============================================================================

/**
 * Formats a token count for display.
 * Converts large numbers to human-readable format (e.g., 200000 -> "200K").
 *
 * @param {number} count - The token count to format.
 * @returns {string} The formatted token count.
 */
function formatTokenCount(count) {
  if (count >= 1000000) {
    return (count / 1000000).toFixed(0) + 'M';
  }
  if (count >= 1000) {
    return (count / 1000).toFixed(0) + 'K';
  }
  return count.toString();
}

/**
 * Displays token usage metadata in a footer below the last assistant message.
 * Called from Xojo after a streaming response completes.
 *
 * @param {number} tokensUsed - The cumulative tokens used in the conversation.
 * @param {number} contextLimit - The model's context window limit.
 * @param {number} tokensPerSecond - The generation speed in tokens per second.
 */
function displayTokenUsage(tokensUsed, contextLimit, tokensPerSecond) {
  var messages = document.querySelectorAll('.message');
  if (messages.length === 0) return;

  var lastMessage = messages[messages.length - 1];
  if (!lastMessage) return;

  // Remove existing footer if any (e.g., from a previous update).
  var existingFooter = lastMessage.querySelector('.message-footer');
  if (existingFooter) {
    existingFooter.remove();
  }

  // Format context limit (200000 -> "200K").
  var limitStr = formatTokenCount(contextLimit);

  // Format tokens per second (only show if > 0).
  var tpsStr = '';
  if (tokensPerSecond > 0) {
    tpsStr = ' \u2022 ' + tokensPerSecond.toFixed(1) + ' tok/sec';
  }

  // Create and append the footer.
  var footer = document.createElement('div');
  footer.className = 'message-footer';
  footer.innerHTML = tokensUsed.toLocaleString() + ' / ' + limitStr + ' tokens' + tpsStr;

  lastMessage.appendChild(footer);
}

// ============================================================================
// SEARCH FUNCTIONALITY
// ============================================================================

// Track the current search query and debounce timer.
var currentSearchQuery = '';
var searchDebounceTimer = null;
var SEARCH_DEBOUNCE_MS = 300;
var isSearchActive = false;

/**
 * Handles input in the search field with debouncing.
 * Waits for the user to stop typing before executing the search.
 *
 * @param {string} query - The current search query.
 */
function handleSearchInput(query) {
  currentSearchQuery = query;

  // Clear any existing debounce timer.
  if (searchDebounceTimer) {
    clearTimeout(searchDebounceTimer);
  }

  // Show/hide clear button based on query content.
  var clearBtn = document.getElementById('clear-search-btn');
  if (clearBtn) {
    if (query.trim() !== '') {
      clearBtn.classList.remove('hidden');
    } else {
      clearBtn.classList.add('hidden');
    }
  }

  // If query is empty, restore the full list.
  if (query.trim() === '') {
    if (isSearchActive) {
      clearSearch();
    }
    return;
  }

  // Debounce the search.
  searchDebounceTimer = setTimeout(function() {
    executeSearch(query);
  }, SEARCH_DEBOUNCE_MS);
}

/**
 * Executes the search by calling Xojo.
 *
 * @param {string} query - The search query to execute.
 */
function executeSearch(query) {
  if (query.trim() === '') return;
  isSearchActive = true;
  executeInXojo('searchConversations', query);
}

/**
 * Clears the search and restores the full conversation list.
 *
 * @param {boolean} skipXojoCallback - If true, doesn't call back to Xojo.
 *                                     Used when called from Xojo to avoid recursion.
 */
function clearSearch(skipXojoCallback) {
  var searchInput = document.getElementById('search-input');
  var clearBtn = document.getElementById('clear-search-btn');

  if (searchInput) {
    searchInput.value = '';
  }
  if (clearBtn) {
    clearBtn.classList.add('hidden');
  }

  currentSearchQuery = '';
  isSearchActive = false;

  // Request the full conversation list from Xojo (unless called from Xojo).
  if (!skipXojoCallback) {
    executeInXojo('clearSearch');
  }
}

/**
 * Highlights search terms in text by wrapping them in <mark> tags.
 *
 * @param {string} text - The text to highlight.
 * @param {string} query - The search term to highlight.
 * @returns {string} HTML with search terms wrapped in <mark> tags.
 */
function highlightSearchTerm(text, query) {
  if (!text || !query) return escapeHtml(text || '');

  // Escape HTML first.
  var escaped = escapeHtml(text);

  // Create a case-insensitive regex to find the query.
  var escapedQuery = query.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
  var regex = new RegExp('(' + escapedQuery + ')', 'gi');

  // Wrap matches in <mark> tags.
  return escaped.replace(regex, '<mark>$1</mark>');
}

/**
 * Creates a search result item with snippet.
 *
 * @param {number} id - The conversation ID.
 * @param {string} title - The conversation title.
 * @param {string} updatedAt - The last updated timestamp.
 * @param {string} snippet - The matching text snippet.
 * @param {string} matchRole - The role that contained the match ('user' or 'assistant').
 * @param {string} query - The search query for highlighting.
 * @returns {HTMLElement} The conversation item element with snippet.
 */
function createSearchResultItem(id, title, updatedAt, snippet, matchRole, query) {
  var item = document.createElement('div');
  item.className = 'conversation-item';
  item.dataset.id = id;

  // Mark as selected if this is the current conversation.
  if (id === selectedConversationId) {
    item.classList.add('selected');
  }

  // Checkbox for edit mode selection.
  var checkbox = document.createElement('input');
  checkbox.type = 'checkbox';
  checkbox.className = 'conversation-checkbox';
  checkbox.addEventListener('click', function(e) {
    e.stopPropagation();
  });
  checkbox.addEventListener('change', function(e) {
    toggleConversationSelection(id, e.target.checked);
  });

  // Title and snippet container.
  var textContainer = document.createElement('div');
  textContainer.style.flex = '1';
  textContainer.style.minWidth = '0'; // Allow text truncation.

  var titleSpan = document.createElement('span');
  titleSpan.className = 'conversation-title';
  titleSpan.textContent = title;
  titleSpan.title = title;

  textContainer.appendChild(titleSpan);

  // Add snippet if available.
  if (snippet) {
    var snippetSpan = document.createElement('span');
    snippetSpan.className = 'conversation-snippet';

    // Add role prefix.
    var rolePrefix = matchRole === 'user' ? 'You: ' : '';
    if (rolePrefix) {
      var roleSpan = document.createElement('span');
      roleSpan.className = 'snippet-role';
      roleSpan.textContent = rolePrefix;
      snippetSpan.appendChild(roleSpan);
    }

    // Add highlighted snippet.
    var snippetText = document.createElement('span');
    snippetText.innerHTML = highlightSearchTerm(snippet, query);
    snippetSpan.appendChild(snippetText);

    textContainer.appendChild(snippetSpan);
  }

  var menuBtn = document.createElement('button');
  menuBtn.className = 'conversation-menu-btn';
  menuBtn.innerHTML = '<svg width="16" height="16" viewBox="0 0 16 16" fill="currentColor"><circle cx="8" cy="3" r="1.5"/><circle cx="8" cy="8" r="1.5"/><circle cx="8" cy="13" r="1.5"/></svg>';
  menuBtn.title = 'More options';

  // Handle menu button click.
  menuBtn.addEventListener('click', function(e) {
    e.stopPropagation();
    showContextMenu(id, e.clientX, e.clientY);
  });

  item.appendChild(checkbox);
  item.appendChild(textContainer);
  item.appendChild(menuBtn);

  // Handle conversation item click.
  item.addEventListener('click', function() {
    if (isEditMode) {
      // In edit mode, toggle selection.
      checkbox.checked = !checkbox.checked;
      toggleConversationSelection(id, checkbox.checked);
    } else {
      // Normal mode - load the conversation.
      if (id === selectedConversationId) return;
      selectConversation(id);
      executeInXojo('selectConversation', String(id));
    }
  });

  return item;
}

/**
 * Sets the search results in the conversation list.
 * Called from Xojo after performing the database search.
 *
 * @param {Array} conversations - Array of matching conversation objects with snippets.
 * @param {string} query - The search query that produced these results.
 */
function setSearchResults(conversations, query) {
  var list = document.getElementById('conversations-list');
  if (!list) return;

  // Clear existing items.
  list.innerHTML = '';

  // If no results, show the no-results message.
  if (!conversations || conversations.length === 0) {
    var noResults = document.createElement('div');
    noResults.className = 'search-no-results';
    noResults.textContent = 'No conversations found';
    list.appendChild(noResults);
    return;
  }

  // Create search result items with snippets.
  for (var i = 0; i < conversations.length; i++) {
    var conv = conversations[i];
    var item = createSearchResultItem(
      conv.id,
      conv.title,
      conv.updatedAt,
      conv.snippet || '',
      conv.matchRole || '',
      query
    );
    list.appendChild(item);
  }

  // Update edit button state.
  updateEditButtonState();
}

/**
 * Initialises the search event handlers.
 */
function initSearchHandlers() {
  var searchInput = document.getElementById('search-input');
  var clearBtn = document.getElementById('clear-search-btn');

  if (searchInput) {
    // Handle input for debounced search.
    searchInput.addEventListener('input', function() {
      handleSearchInput(this.value);
    });

    // Handle Escape key to clear search.
    searchInput.addEventListener('keydown', function(e) {
      if (e.key === 'Escape') {
        e.preventDefault();
        clearSearch();
        this.blur();
      }
    });
  }

  if (clearBtn) {
    clearBtn.addEventListener('click', function() {
      clearSearch();
      // Focus the search input after clearing.
      if (searchInput) {
        searchInput.focus();
      }
    });
  }
}

// ============================================================================
// SIDEBAR MANAGEMENT
// ============================================================================

// Track the currently selected conversation ID.
var selectedConversationId = null;

// Track the conversation ID for context menu actions.
var contextMenuConversationId = null;

// Track the pending project index for switch confirmation.
var pendingProjectIndex = null;

// Sidebar resize constraints.
var SIDEBAR_MIN_WIDTH = 250;
var SIDEBAR_MAX_WIDTH = 500;
var SIDEBAR_DEFAULT_WIDTH = 250;

// Track resize state.
var isResizing = false;
var resizeStartX = 0;
var resizeStartWidth = 0;

// Edit mode state.
var isEditMode = false;
var selectedForDeletion = new Set();

/**
 * Updates the edit button's enabled state based on conversation count.
 */
function updateEditButtonState() {
  var editBtn = document.getElementById('edit-btn');
  var list = document.getElementById('conversations-list');
  if (editBtn && list) {
    var hasConversations = list.children.length > 0;
    editBtn.disabled = !hasConversations;
  }
}

/**
 * Populates the conversations list in the sidebar.
 * Called from Xojo after loading conversations from the database.
 *
 * @param {Array} conversations - Array of conversation objects with id, title, updatedAt.
 */
function setConversationsList(conversations) {
  var list = document.getElementById('conversations-list');
  if (!list) return;

  // Clear existing items.
  list.innerHTML = '';

  // Create conversation items.
  for (var i = 0; i < conversations.length; i++) {
    var conv = conversations[i];
    var item = createConversationItem(conv.id, conv.title, conv.updatedAt);
    list.appendChild(item);
  }

  // Update edit button state.
  updateEditButtonState();
}

/**
 * Creates a conversation item element.
 *
 * @param {number} id - The conversation ID.
 * @param {string} title - The conversation title.
 * @param {string} updatedAt - The last updated timestamp.
 * @returns {HTMLElement} The conversation item element.
 */
function createConversationItem(id, title, updatedAt) {
  var item = document.createElement('div');
  item.className = 'conversation-item';
  item.dataset.id = id;

  // Mark as selected if this is the current conversation (for viewing).
  if (id === selectedConversationId) {
    item.classList.add('selected');
  }

  // Checkbox for edit mode selection.
  var checkbox = document.createElement('input');
  checkbox.type = 'checkbox';
  checkbox.className = 'conversation-checkbox';
  checkbox.addEventListener('click', function(e) {
    e.stopPropagation();
  });
  checkbox.addEventListener('change', function(e) {
    toggleConversationSelection(id, e.target.checked);
  });

  var titleSpan = document.createElement('span');
  titleSpan.className = 'conversation-title';
  titleSpan.textContent = title;
  titleSpan.title = title;

  var menuBtn = document.createElement('button');
  menuBtn.className = 'conversation-menu-btn';
  menuBtn.innerHTML = '<svg width="16" height="16" viewBox="0 0 16 16" fill="currentColor"><circle cx="8" cy="3" r="1.5"/><circle cx="8" cy="8" r="1.5"/><circle cx="8" cy="13" r="1.5"/></svg>';
  menuBtn.title = 'More options';

  // Handle menu button click.
  menuBtn.addEventListener('click', function(e) {
    e.stopPropagation();
    showContextMenu(id, e.clientX, e.clientY);
  });

  item.appendChild(checkbox);
  item.appendChild(titleSpan);
  item.appendChild(menuBtn);

  // Handle conversation item click.
  item.addEventListener('click', function() {
    if (isEditMode) {
      // In edit mode, toggle selection.
      checkbox.checked = !checkbox.checked;
      toggleConversationSelection(id, checkbox.checked);
    } else {
      // Normal mode - load the conversation.
      if (id === selectedConversationId) return;
      selectConversation(id);
      executeInXojo('selectConversation', String(id));
    }
  });

  return item;
}

/**
 * Selects a conversation by ID (highlights it in the sidebar).
 * Called from Xojo when a conversation is loaded.
 *
 * @param {number} id - The conversation ID to select.
 */
function selectConversation(id) {
  selectedConversationId = id;

  // Update visual selection.
  var items = document.querySelectorAll('.conversation-item');
  for (var i = 0; i < items.length; i++) {
    var item = items[i];
    if (parseInt(item.dataset.id) === id) {
      item.classList.add('selected');
    } else {
      item.classList.remove('selected');
    }
  }
}

/**
 * Clears the conversation selection (deselects all).
 * Called from Xojo when starting a new conversation.
 */
function clearConversationSelection() {
  selectedConversationId = null;

  var items = document.querySelectorAll('.conversation-item');
  for (var i = 0; i < items.length; i++) {
    items[i].classList.remove('selected');
  }
}

/**
 * Updates a conversation's title in the sidebar.
 * Called from Xojo after title generation completes.
 *
 * @param {number} id - The conversation ID.
 * @param {string} title - The new title.
 */
function updateConversationTitle(id, title) {
  var item = document.querySelector('.conversation-item[data-id="' + id + '"]');
  if (item) {
    var titleSpan = item.querySelector('.conversation-title');
    if (titleSpan) {
      titleSpan.textContent = title;
      titleSpan.title = title;
    }
  }
}

/**
 * Prepends a new conversation to the top of the list.
 * Called from Xojo when a new conversation is created.
 *
 * @param {number} id - The conversation ID.
 * @param {string} title - The conversation title.
 * @param {string} updatedAt - The last updated timestamp.
 */
function prependConversation(id, title, updatedAt) {
  var list = document.getElementById('conversations-list');
  if (!list) return;

  var item = createConversationItem(id, title, updatedAt);
  list.insertBefore(item, list.firstChild);

  // Update edit button state.
  updateEditButtonState();
}

/**
 * Removes a conversation from the sidebar list.
 * Called from Xojo after a conversation is deleted.
 *
 * @param {number} id - The conversation ID to remove.
 */
function removeConversation(id) {
  var item = document.querySelector('.conversation-item[data-id="' + id + '"]');
  if (item) {
    item.remove();
  }

  // Clear selection if this was the selected conversation.
  if (id === selectedConversationId) {
    selectedConversationId = null;
  }

  // Also remove from deletion selection if in edit mode.
  selectedForDeletion.delete(id);

  // Update edit button state.
  updateEditButtonState();
}

// ============================================================================
// EDIT MODE (Multi-select for deletion)
// ============================================================================

/**
 * Enters edit mode for multi-select deletion.
 * Shows checkboxes on conversation items and the selection toolbar.
 */
function enterEditMode() {
  isEditMode = true;
  selectedForDeletion.clear();

  var sidebar = document.getElementById('sidebar');
  var editBtn = document.getElementById('edit-btn');
  var toolbar = document.getElementById('selection-toolbar');

  if (sidebar) {
    sidebar.classList.add('edit-mode');
  }
  if (editBtn) {
    editBtn.classList.add('hidden');
  }
  if (toolbar) {
    toolbar.classList.remove('hidden');
  }

  updateSelectionCount();
}

/**
 * Exits edit mode, clearing all selections.
 * Hides checkboxes and the selection toolbar.
 */
function exitEditMode() {
  isEditMode = false;
  selectedForDeletion.clear();

  var sidebar = document.getElementById('sidebar');
  var editBtn = document.getElementById('edit-btn');
  var toolbar = document.getElementById('selection-toolbar');

  if (sidebar) {
    sidebar.classList.remove('edit-mode');
  }
  if (editBtn) {
    editBtn.classList.remove('hidden');
  }
  if (toolbar) {
    toolbar.classList.add('hidden');
  }

  // Uncheck all checkboxes and remove selected class.
  var checkboxes = document.querySelectorAll('.conversation-checkbox');
  for (var i = 0; i < checkboxes.length; i++) {
    checkboxes[i].checked = false;
  }

  // Remove 'selected' class added by edit mode (restore normal selection state).
  var items = document.querySelectorAll('.conversation-item');
  for (var j = 0; j < items.length; j++) {
    var item = items[j];
    var itemId = parseInt(item.dataset.id);
    // Restore correct selected state based on currently viewed conversation.
    if (itemId === selectedConversationId) {
      item.classList.add('selected');
    } else {
      item.classList.remove('selected');
    }
  }
}

/**
 * Toggles selection of a conversation for deletion.
 *
 * @param {number} id - The conversation ID.
 * @param {boolean} selected - Whether the conversation is selected.
 */
function toggleConversationSelection(id, selected) {
  if (selected) {
    selectedForDeletion.add(id);
  } else {
    selectedForDeletion.delete(id);
  }

  // Update visual state.
  var item = document.querySelector('.conversation-item[data-id="' + id + '"]');
  if (item) {
    if (selected) {
      item.classList.add('selected');
    } else {
      item.classList.remove('selected');
    }
  }

  updateSelectionCount();
}

/**
 * Updates the delete button text and state based on selection count.
 */
function updateSelectionCount() {
  var deleteBtn = document.getElementById('delete-selected-btn');
  var count = selectedForDeletion.size;

  if (deleteBtn) {
    if (count === 0) {
      deleteBtn.textContent = 'Delete';
      deleteBtn.disabled = true;
    } else {
      deleteBtn.textContent = 'Delete (' + count + ')';
      deleteBtn.disabled = false;
    }
  }
}

/**
 * Shows the bulk delete confirmation dialog.
 */
function showBulkDeleteDialog() {
  var count = selectedForDeletion.size;
  if (count === 0) return;

  var dialog = document.getElementById('bulk-delete-dialog');
  var countSpan = document.getElementById('bulk-delete-count');

  if (dialog && countSpan) {
    countSpan.textContent = count;
    dialog.classList.remove('hidden');
  }
}

/**
 * Hides the bulk delete confirmation dialog.
 */
function hideBulkDeleteDialog() {
  var dialog = document.getElementById('bulk-delete-dialog');
  if (dialog) {
    dialog.classList.add('hidden');
  }
}

/**
 * Confirms bulk deletion of selected conversations.
 * Sends the list of IDs to Xojo for deletion.
 */
function confirmBulkDelete() {
  if (selectedForDeletion.size === 0) {
    hideBulkDeleteDialog();
    return;
  }

  // Convert Set to Array for JSON serialization.
  var idsToDelete = Array.from(selectedForDeletion);

  // Send to Xojo as JSON array.
  executeInXojo('deleteConversations', JSON.stringify(idsToDelete));

  hideBulkDeleteDialog();
  exitEditMode();
}

// Store the sidebar width before collapsing so we can restore it.
var sidebarWidthBeforeCollapse = SIDEBAR_DEFAULT_WIDTH;

/**
 * Toggles the sidebar collapsed state.
 */
function toggleSidebar() {
  var sidebar = document.getElementById('sidebar');
  var expandBtn = document.getElementById('expand-sidebar-btn');

  if (sidebar.classList.contains('collapsed')) {
    // Expand sidebar - restore previous width.
    sidebar.classList.remove('collapsed');
    sidebar.style.width = sidebarWidthBeforeCollapse + 'px';
    document.body.style.setProperty('--sidebar-width', sidebarWidthBeforeCollapse + 'px');
    expandBtn.classList.add('hidden');
    document.body.classList.remove('sidebar-collapsed');
  } else {
    // Collapse sidebar - save current width first.
    sidebarWidthBeforeCollapse = sidebar.offsetWidth;
    sidebar.classList.add('collapsed');
    expandBtn.classList.remove('hidden');
    document.body.classList.add('sidebar-collapsed');
  }
}

/**
 * Shows the context menu for a conversation.
 *
 * @param {number} id - The conversation ID.
 * @param {number} x - The x coordinate for the menu.
 * @param {number} y - The y coordinate for the menu.
 */
function showContextMenu(id, x, y) {
  contextMenuConversationId = id;

  var menu = document.getElementById('context-menu');
  menu.classList.remove('hidden');

  // Position the menu.
  menu.style.left = x + 'px';
  menu.style.top = y + 'px';

  // Ensure menu stays within viewport.
  var rect = menu.getBoundingClientRect();
  if (rect.right > window.innerWidth) {
    menu.style.left = (window.innerWidth - rect.width - 8) + 'px';
  }
  if (rect.bottom > window.innerHeight) {
    menu.style.top = (window.innerHeight - rect.height - 8) + 'px';
  }
}

/**
 * Hides the context menu.
 */
function hideContextMenu() {
  var menu = document.getElementById('context-menu');
  menu.classList.add('hidden');
  contextMenuConversationId = null;
}

// ============================================================================
// TEXT AND LINK CONTEXT MENUS
// ============================================================================

// Track the link URL for the link context menu.
var contextMenuLinkUrl = null;

/**
 * Shows the text context menu for copying selected text.
 *
 * @param {number} x - The x coordinate for the menu.
 * @param {number} y - The y coordinate for the menu.
 */
function showTextContextMenu(x, y) {
  var menu = document.getElementById('text-context-menu');
  if (!menu) return;

  menu.classList.remove('hidden');
  menu.style.left = x + 'px';
  menu.style.top = y + 'px';

  // Ensure menu stays within viewport.
  var rect = menu.getBoundingClientRect();
  if (rect.right > window.innerWidth) {
    menu.style.left = (window.innerWidth - rect.width - 8) + 'px';
  }
  if (rect.bottom > window.innerHeight) {
    menu.style.top = (window.innerHeight - rect.height - 8) + 'px';
  }
}

/**
 * Hides the text context menu.
 */
function hideTextContextMenu() {
  var menu = document.getElementById('text-context-menu');
  if (menu) {
    menu.classList.add('hidden');
  }
}

/**
 * Shows the link context menu for link operations.
 *
 * @param {number} x - The x coordinate for the menu.
 * @param {number} y - The y coordinate for the menu.
 * @param {string} href - The URL of the link.
 */
function showLinkContextMenu(x, y, href) {
  var menu = document.getElementById('link-context-menu');
  if (!menu) return;

  contextMenuLinkUrl = href;

  menu.classList.remove('hidden');
  menu.style.left = x + 'px';
  menu.style.top = y + 'px';

  // Ensure menu stays within viewport.
  var rect = menu.getBoundingClientRect();
  if (rect.right > window.innerWidth) {
    menu.style.left = (window.innerWidth - rect.width - 8) + 'px';
  }
  if (rect.bottom > window.innerHeight) {
    menu.style.top = (window.innerHeight - rect.height - 8) + 'px';
  }
}

/**
 * Hides the link context menu.
 */
function hideLinkContextMenu() {
  var menu = document.getElementById('link-context-menu');
  if (menu) {
    menu.classList.add('hidden');
  }
  contextMenuLinkUrl = null;
}

/**
 * Copies the currently selected text to the clipboard.
 */
function copySelectedText() {
  var selection = window.getSelection();
  if (!selection || selection.toString().trim() === '') {
    hideTextContextMenu();
    return;
  }

  var textToCopy = selection.toString();

  if (navigator.clipboard) {
    navigator.clipboard.writeText(textToCopy).then(function() {
      jsLog('info', 'Selected text copied to clipboard');
    }).catch(function(err) {
      jsLog('error', 'Failed to copy selected text: ' + (err.message || err));
      // Fall back to Xojo clipboard.
      try {
        executeInXojo('copyToClipboard', textToCopy);
      } catch (e) {
        jsLog('error', 'Xojo clipboard fallback failed: ' + (e.message || e));
      }
    });
  } else {
    // Use Xojo clipboard fallback.
    try {
      executeInXojo('copyToClipboard', textToCopy);
    } catch (e) {
      jsLog('error', 'Xojo clipboard fallback failed: ' + (e.message || e));
    }
  }

  hideTextContextMenu();
}

/**
 * Copies the link URL to the clipboard.
 */
function copyLinkUrl() {
  if (!contextMenuLinkUrl) {
    hideLinkContextMenu();
    return;
  }

  if (navigator.clipboard) {
    navigator.clipboard.writeText(contextMenuLinkUrl).then(function() {
      jsLog('info', 'Link URL copied to clipboard');
    }).catch(function(err) {
      jsLog('error', 'Failed to copy link URL: ' + (err.message || err));
      // Fall back to Xojo clipboard.
      try {
        executeInXojo('copyToClipboard', contextMenuLinkUrl);
      } catch (e) {
        jsLog('error', 'Xojo clipboard fallback failed: ' + (e.message || e));
      }
    });
  } else {
    // Use Xojo clipboard fallback.
    try {
      executeInXojo('copyToClipboard', contextMenuLinkUrl);
    } catch (e) {
      jsLog('error', 'Xojo clipboard fallback failed: ' + (e.message || e));
    }
  }

  hideLinkContextMenu();
}

/**
 * Opens the link URL in the system's default browser.
 */
function openLinkInBrowser() {
  if (!contextMenuLinkUrl) {
    hideLinkContextMenu();
    return;
  }

  // Send the URL to Xojo to open in the system browser.
  executeInXojo('openInBrowser', contextMenuLinkUrl);
  hideLinkContextMenu();
}

/**
 * Shows the delete confirmation dialog.
 * Saves the conversation ID before hiding the context menu.
 */
function showDeleteDialog() {
  // Save the ID before hiding the context menu (which clears it).
  var idToDelete = contextMenuConversationId;
  hideContextMenu();
  // Restore the ID for the confirmation dialog.
  contextMenuConversationId = idToDelete;
  var dialog = document.getElementById('delete-dialog');
  dialog.classList.remove('hidden');
}

/**
 * Hides the delete confirmation dialog.
 */
function hideDeleteDialog() {
  var dialog = document.getElementById('delete-dialog');
  dialog.classList.add('hidden');
}

/**
 * Confirms deletion of the conversation.
 */
function confirmDelete() {
  if (contextMenuConversationId !== null) {
    executeInXojo('deleteConversation', String(contextMenuConversationId));
  }
  hideDeleteDialog();
  contextMenuConversationId = null;
}

/**
 * Shows the rename dialog.
 * Populates the input with the current title for editing.
 */
function showRenameDialog() {
  // Save the ID before hiding the context menu (which clears it).
  var idToRename = contextMenuConversationId;
  hideContextMenu();
  // Restore the ID for the rename dialog.
  contextMenuConversationId = idToRename;

  // Get the current title from the sidebar.
  var item = document.querySelector('.conversation-item[data-id="' + idToRename + '"]');
  var currentTitle = '';
  if (item) {
    var titleSpan = item.querySelector('.conversation-title');
    if (titleSpan) {
      currentTitle = titleSpan.textContent;
    }
  }

  // Show the dialog and populate the input.
  var dialog = document.getElementById('rename-dialog');
  var input = document.getElementById('rename-input');
  if (dialog && input) {
    input.value = currentTitle;
    dialog.classList.remove('hidden');
    // Focus and select all text for easy replacement.
    input.focus();
    input.select();
  }
}

/**
 * Hides the rename dialog.
 */
function hideRenameDialog() {
  var dialog = document.getElementById('rename-dialog');
  if (dialog) {
    dialog.classList.add('hidden');
  }
}

/**
 * Confirms renaming of the conversation.
 * Sends the new title to Xojo for persistence.
 */
function confirmRename() {
  var input = document.getElementById('rename-input');
  if (input && contextMenuConversationId !== null) {
    var newTitle = input.value.trim();
    if (newTitle !== '') {
      executeInXojo('renameConversation', String(contextMenuConversationId), newTitle);
    }
  }
  hideRenameDialog();
  contextMenuConversationId = null;
}

/**
 * Shows the project switch warning dialog.
 * Called from Xojo when the user attempts to switch projects mid-conversation.
 *
 * @param {string} originalProjectName - The name of the original project.
 * @param {number} newProjectIndex - The index of the project the user wants to switch to.
 */
function showProjectSwitchDialog(originalProjectName, newProjectIndex) {
  pendingProjectIndex = newProjectIndex;
  var nameSpan = document.getElementById('original-project-name');
  if (nameSpan) {
    nameSpan.textContent = originalProjectName;
  }
  var dialog = document.getElementById('project-switch-dialog');
  if (dialog) {
    dialog.classList.remove('hidden');
  }
}

/**
 * Hides the project switch warning dialog.
 */
function hideProjectSwitchDialog() {
  var dialog = document.getElementById('project-switch-dialog');
  if (dialog) {
    dialog.classList.add('hidden');
  }
  pendingProjectIndex = null;
}

/**
 * Handles the "New Conversation" button in the project switch dialog.
 * Starts a new conversation and then switches to the requested project.
 */
function confirmProjectSwitchNewConversation() {
  var indexToSelect = pendingProjectIndex;
  hideProjectSwitchDialog();
  executeInXojo('newChat');
  // After new conversation is created, select the project.
  if (indexToSelect !== null) {
    setTimeout(function() {
      executeInXojo('selectIDEProject', String(indexToSelect));
    }, 100);
  }
}

/**
 * Handles the "Switch Anyway" button in the project switch dialog.
 * Switches to the requested project without starting a new conversation.
 */
function confirmProjectSwitchAnyway() {
  if (pendingProjectIndex !== null) {
    executeInXojo('selectIDEProject', String(pendingProjectIndex));
  }
  hideProjectSwitchDialog();
}

// Track pending project for connection dialog.
var pendingConnectProject = null;

/**
 * Shows the project connection warning dialog.
 * Called from Xojo when the IDE connects to a different project mid-conversation.
 *
 * @param {string} originalProjectName - The name of the project this conversation is linked to.
 * @param {string} newProjectPath - The path of the newly connected project.
 * @param {string} newProjectName - The name of the newly connected project.
 */
function showProjectConnectDialog(originalProjectName, newProjectPath, newProjectName) {
  pendingConnectProject = { path: newProjectPath, name: newProjectName };
  var nameSpan = document.getElementById('connected-project-name');
  if (nameSpan) {
    nameSpan.textContent = originalProjectName;
  }
  var dialog = document.getElementById('project-connect-dialog');
  if (dialog) {
    dialog.classList.remove('hidden');
  }
}

/**
 * Hides the project connection warning dialog.
 */
function hideProjectConnectDialog() {
  var dialog = document.getElementById('project-connect-dialog');
  if (dialog) {
    dialog.classList.add('hidden');
  }
  pendingConnectProject = null;
}

/**
 * Handles the "New Conversation" button in the project connection dialog.
 * Requests a new conversation and associates it with the new project.
 */
function confirmProjectConnectNewConversation() {
  var projectInfo = pendingConnectProject;
  hideProjectConnectDialog();
  // Request a new conversation for the connected project.
  executeInXojo('projectConnectNewConversation', projectInfo ? projectInfo.path : '', projectInfo ? projectInfo.name : '');
}

/**
 * Starts resizing the sidebar.
 *
 * @param {MouseEvent} e - The mousedown event.
 */
function startResize(e) {
  var sidebar = document.getElementById('sidebar');
  if (!sidebar || sidebar.classList.contains('collapsed')) return;

  isResizing = true;
  resizeStartX = e.clientX;
  resizeStartWidth = sidebar.offsetWidth;

  // Add classes to disable transitions and show dragging state.
  sidebar.classList.add('resizing');
  document.body.classList.add('sidebar-resizing');
  document.getElementById('sidebar-resize-handle').classList.add('dragging');

  // Prevent text selection during drag.
  e.preventDefault();
}

/**
 * Handles mouse movement during sidebar resize.
 *
 * @param {MouseEvent} e - The mousemove event.
 */
function handleResize(e) {
  if (!isResizing) return;

  var sidebar = document.getElementById('sidebar');
  if (!sidebar) return;

  // Calculate new width based on mouse position.
  var delta = e.clientX - resizeStartX;
  var newWidth = resizeStartWidth + delta;

  // Enforce min/max constraints.
  newWidth = Math.max(SIDEBAR_MIN_WIDTH, Math.min(SIDEBAR_MAX_WIDTH, newWidth));

  // Update sidebar width.
  sidebar.style.width = newWidth + 'px';

  // Update CSS variable for input area positioning.
  document.body.style.setProperty('--sidebar-width', newWidth + 'px');
}

/**
 * Ends sidebar resizing.
 */
function stopResize() {
  if (!isResizing) return;

  isResizing = false;

  var sidebar = document.getElementById('sidebar');
  if (sidebar) {
    sidebar.classList.remove('resizing');
  }
  document.body.classList.remove('sidebar-resizing');

  var handle = document.getElementById('sidebar-resize-handle');
  if (handle) {
    handle.classList.remove('dragging');
  }
}

/**
 * Initialises sidebar event handlers.
 */
function initSidebarHandlers() {
  // New Chat button.
  var newChatBtn = document.getElementById('new-chat-btn');
  if (newChatBtn) {
    newChatBtn.addEventListener('click', function() {
      executeInXojo('newChat');
    });
  }

  // Toggle sidebar button.
  var toggleBtn = document.getElementById('toggle-sidebar-btn');
  if (toggleBtn) {
    toggleBtn.addEventListener('click', toggleSidebar);
  }

  // Expand sidebar button.
  var expandBtn = document.getElementById('expand-sidebar-btn');
  if (expandBtn) {
    expandBtn.addEventListener('click', toggleSidebar);
  }

  // Sidebar resize handle.
  var resizeHandle = document.getElementById('sidebar-resize-handle');
  if (resizeHandle) {
    resizeHandle.addEventListener('mousedown', startResize);
  }

  // Global mouse events for resize (need to track even outside the handle).
  document.addEventListener('mousemove', handleResize);
  document.addEventListener('mouseup', stopResize);

  // Edit button for multi-select mode.
  var editBtn = document.getElementById('edit-btn');
  if (editBtn) {
    editBtn.addEventListener('click', enterEditMode);
  }

  // Selection toolbar buttons.
  var cancelSelectionBtn = document.getElementById('cancel-selection-btn');
  if (cancelSelectionBtn) {
    cancelSelectionBtn.addEventListener('click', exitEditMode);
  }

  var deleteSelectedBtn = document.getElementById('delete-selected-btn');
  if (deleteSelectedBtn) {
    deleteSelectedBtn.addEventListener('click', showBulkDeleteDialog);
  }

  // Bulk delete dialog buttons.
  var bulkDeleteCancelBtn = document.getElementById('bulk-delete-cancel-btn');
  if (bulkDeleteCancelBtn) {
    bulkDeleteCancelBtn.addEventListener('click', hideBulkDeleteDialog);
  }

  var bulkDeleteConfirmBtn = document.getElementById('bulk-delete-confirm-btn');
  if (bulkDeleteConfirmBtn) {
    bulkDeleteConfirmBtn.addEventListener('click', confirmBulkDelete);
  }

  // Close bulk delete dialog when clicking overlay.
  var bulkDeleteDialog = document.getElementById('bulk-delete-dialog');
  if (bulkDeleteDialog) {
    bulkDeleteDialog.addEventListener('click', function(e) {
      if (e.target === bulkDeleteDialog) {
        hideBulkDeleteDialog();
      }
    });
  }

  // Rename button in context menu.
  var renameBtn = document.getElementById('rename-conversation-btn');
  if (renameBtn) {
    renameBtn.addEventListener('click', showRenameDialog);
  }

  // Delete button in context menu.
  var deleteBtn = document.getElementById('delete-conversation-btn');
  if (deleteBtn) {
    deleteBtn.addEventListener('click', showDeleteDialog);
  }

  // Delete dialog buttons.
  var cancelBtn = document.getElementById('delete-cancel-btn');
  if (cancelBtn) {
    cancelBtn.addEventListener('click', hideDeleteDialog);
  }

  var confirmBtn = document.getElementById('delete-confirm-btn');
  if (confirmBtn) {
    confirmBtn.addEventListener('click', confirmDelete);
  }

  // Rename dialog buttons.
  var renameCancelBtn = document.getElementById('rename-cancel-btn');
  if (renameCancelBtn) {
    renameCancelBtn.addEventListener('click', hideRenameDialog);
  }

  var renameConfirmBtn = document.getElementById('rename-confirm-btn');
  if (renameConfirmBtn) {
    renameConfirmBtn.addEventListener('click', confirmRename);
  }

  // Handle Enter key in rename input.
  var renameInput = document.getElementById('rename-input');
  if (renameInput) {
    renameInput.addEventListener('keydown', function(e) {
      if (e.key === 'Enter') {
        e.preventDefault();
        confirmRename();
      } else if (e.key === 'Escape') {
        e.preventDefault();
        hideRenameDialog();
      }
    });
  }

  // Close context menu when clicking outside.
  document.addEventListener('click', function(e) {
    var menu = document.getElementById('context-menu');
    if (!menu.classList.contains('hidden') && !menu.contains(e.target)) {
      hideContextMenu();
    }

    // Also close text and link context menus.
    var textMenu = document.getElementById('text-context-menu');
    if (textMenu && !textMenu.classList.contains('hidden') && !textMenu.contains(e.target)) {
      hideTextContextMenu();
    }

    var linkMenu = document.getElementById('link-context-menu');
    if (linkMenu && !linkMenu.classList.contains('hidden') && !linkMenu.contains(e.target)) {
      hideLinkContextMenu();
    }
  });

  // Text context menu - Copy button.
  var copyTextBtn = document.getElementById('copy-text-btn');
  if (copyTextBtn) {
    copyTextBtn.addEventListener('click', copySelectedText);
  }

  // Link context menu - Copy Link button.
  var copyLinkBtn = document.getElementById('copy-link-btn');
  if (copyLinkBtn) {
    copyLinkBtn.addEventListener('click', copyLinkUrl);
  }

  // Link context menu - Open in Browser button.
  var openLinkBtn = document.getElementById('open-link-btn');
  if (openLinkBtn) {
    openLinkBtn.addEventListener('click', openLinkInBrowser);
  }

  // Close delete dialog when clicking overlay.
  var dialogOverlay = document.getElementById('delete-dialog');
  if (dialogOverlay) {
    dialogOverlay.addEventListener('click', function(e) {
      if (e.target === dialogOverlay) {
        hideDeleteDialog();
      }
    });
  }

  // Close rename dialog when clicking overlay.
  var renameDialogOverlay = document.getElementById('rename-dialog');
  if (renameDialogOverlay) {
    renameDialogOverlay.addEventListener('click', function(e) {
      if (e.target === renameDialogOverlay) {
        hideRenameDialog();
      }
    });
  }

  // IDE status click handler - show projects popup.
  var ideStatus = document.getElementById('ide-status');
  if (ideStatus) {
    ideStatus.addEventListener('click', function(e) {
      e.stopPropagation();
      var popup = document.getElementById('ide-projects-popup');
      if (popup && !popup.classList.contains('hidden')) {
        hideIDEProjectsPopup();
      } else {
        showIDEProjectsPopup();
      }
    });
  }

  // Close IDE projects popup when clicking outside.
  document.addEventListener('click', function(e) {
    var popup = document.getElementById('ide-projects-popup');
    var ideStatus = document.getElementById('ide-status');
    if (popup && !popup.classList.contains('hidden')) {
      if (!popup.contains(e.target) && !ideStatus.contains(e.target)) {
        hideIDEProjectsPopup();
      }
    }
  });

  // Project switch dialog buttons.
  var projectSwitchCancelBtn = document.getElementById('project-switch-cancel-btn');
  if (projectSwitchCancelBtn) {
    projectSwitchCancelBtn.addEventListener('click', hideProjectSwitchDialog);
  }

  var projectSwitchNewBtn = document.getElementById('project-switch-new-btn');
  if (projectSwitchNewBtn) {
    projectSwitchNewBtn.addEventListener('click', confirmProjectSwitchNewConversation);
  }

  var projectSwitchAnywayBtn = document.getElementById('project-switch-anyway-btn');
  if (projectSwitchAnywayBtn) {
    projectSwitchAnywayBtn.addEventListener('click', confirmProjectSwitchAnyway);
  }

  // Close project switch dialog when clicking overlay.
  var projectSwitchDialog = document.getElementById('project-switch-dialog');
  if (projectSwitchDialog) {
    projectSwitchDialog.addEventListener('click', function(e) {
      if (e.target === projectSwitchDialog) {
        hideProjectSwitchDialog();
      }
    });
  }

  // Project connection dialog buttons.
  var projectConnectCancelBtn = document.getElementById('project-connect-cancel-btn');
  if (projectConnectCancelBtn) {
    projectConnectCancelBtn.addEventListener('click', hideProjectConnectDialog);
  }

  var projectConnectNewBtn = document.getElementById('project-connect-new-btn');
  if (projectConnectNewBtn) {
    projectConnectNewBtn.addEventListener('click', confirmProjectConnectNewConversation);
  }

  // Close project connect dialog when clicking overlay.
  var projectConnectDialog = document.getElementById('project-connect-dialog');
  if (projectConnectDialog) {
    projectConnectDialog.addEventListener('click', function(e) {
      if (e.target === projectConnectDialog) {
        hideProjectConnectDialog();
      }
    });
  }

  // Project mismatch banner dismiss button.
  var mismatchDismissBtn = document.getElementById('project-mismatch-dismiss');
  if (mismatchDismissBtn) {
    mismatchDismissBtn.addEventListener('click', hideProjectMismatchBanner);
  }
}

// ============================================================================
// IDE CONNECTION STATUS
// ============================================================================

/**
 * Updates the IDE connection status indicator.
 * Called from Xojo via ExecuteJavaScript.
 *
 * @param {string} state - The connection state: "disconnected", "connecting", "connected", or "error".
 * @param {string} projectName - The project name when connected (empty string if no project).
 * @param {string} projectPath - The full project path for tooltip (empty string if no project).
 */
function updateIDEStatus(state, projectName, projectPath) {
  var container = document.getElementById('ide-status');
  var indicator = container ? container.querySelector('.ide-status-indicator') : null;
  var text = container ? container.querySelector('.ide-status-text') : null;

  if (!container || !indicator || !text) return;

  // Remove all state classes from indicator.
  indicator.classList.remove('disconnected', 'connecting', 'connected', 'error');

  // Remove has-project class from container.
  container.classList.remove('has-project');

  // Update based on state.
  switch (state) {
    case 'disconnected':
      indicator.classList.add('disconnected');
      text.textContent = 'IDE Disconnected';
      container.title = '';
      break;

    case 'connecting':
      indicator.classList.add('connecting');
      text.textContent = 'Connecting to IDE...';
      container.title = '';
      break;

    case 'connected':
      indicator.classList.add('connected');
      if (projectName && projectName !== '') {
        text.textContent = projectName;
        container.classList.add('has-project');
        container.title = projectPath || projectName;
      } else {
        text.textContent = 'IDE Connected';
        container.title = 'Connected to Xojo IDE - no project selected';
      }
      break;

    case 'error':
      indicator.classList.add('error');
      text.textContent = 'IDE Error';
      container.title = 'An error occurred with the IDE connection';
      break;

    default:
      indicator.classList.add('disconnected');
      text.textContent = 'IDE Disconnected';
      container.title = '';
  }
}

// Track the current IDE connection state for the popup.
var currentIDEState = 'disconnected';

/**
 * Shows the IDE projects popup positioned above the IDE status indicator.
 * Requests the project list from Xojo.
 */
function showIDEProjectsPopup() {
  // Don't show popup during streaming.
  if (!inputEnabled) return;

  var popup = document.getElementById('ide-projects-popup');
  var ideStatus = document.getElementById('ide-status');

  if (!popup || !ideStatus) return;

  // Position the popup above the IDE status indicator.
  var statusRect = ideStatus.getBoundingClientRect();
  popup.style.left = statusRect.left + 'px';
  popup.style.bottom = (window.innerHeight - statusRect.top + 4) + 'px';

  // Show the popup.
  popup.classList.remove('hidden');

  // Request the project list from Xojo.
  executeInXojo('requestIDEProjects');
}

/**
 * Hides the IDE projects popup.
 */
function hideIDEProjectsPopup() {
  var popup = document.getElementById('ide-projects-popup');
  if (popup) {
    popup.classList.add('hidden');
  }
}

/**
 * Populates the IDE projects popup with a list of projects.
 * Called from Xojo via ExecuteJavaScript.
 *
 * @param {Array} projects - Array of project objects with index, name, isSelected.
 * @param {string} state - The current IDE connection state.
 */
function setIDEProjects(projects, state) {
  var list = document.getElementById('ide-projects-list');
  if (!list) return;

  // Update the tracked state.
  currentIDEState = state;

  // Clear existing items.
  list.innerHTML = '';

  // If not connected, show disconnected message with connect button.
  if (state === 'disconnected' || state === 'error') {
    var msg = document.createElement('div');
    msg.className = 'ide-projects-disconnected';
    msg.textContent = state === 'error' ? 'IDE connection error' : 'Not connected to IDE';
    list.appendChild(msg);

    // Add a connect button.
    var connectBtn = document.createElement('button');
    connectBtn.className = 'ide-connect-button';
    connectBtn.textContent = 'Connect to IDE';
    connectBtn.addEventListener('click', function() {
      // Show connecting state immediately.
      msg.textContent = 'Connecting...';
      connectBtn.disabled = true;
      connectBtn.textContent = 'Connecting...';
      // Request connection from Xojo.
      executeInXojo('connectToIDE');
      // Hide the popup after a short delay to allow state update.
      setTimeout(function() {
        hideIDEProjectsPopup();
      }, 500);
    });
    list.appendChild(connectBtn);
    return;
  }

  // If connecting, show connecting message.
  if (state === 'connecting') {
    var msg = document.createElement('div');
    msg.className = 'ide-projects-disconnected';
    msg.textContent = 'Connecting to IDE...';
    list.appendChild(msg);
    return;
  }

  // If no projects are open.
  if (!projects || projects.length === 0) {
    var empty = document.createElement('div');
    empty.className = 'ide-projects-empty';
    empty.textContent = 'No projects open in IDE';
    list.appendChild(empty);
    return;
  }

  // Add project items.
  for (var i = 0; i < projects.length; i++) {
    var project = projects[i];
    var item = document.createElement('div');
    item.className = 'ide-project-item';
    if (project.isSelected) {
      item.classList.add('selected');
    }
    item.setAttribute('data-index', project.index);

    var indicator = document.createElement('span');
    indicator.className = 'ide-project-indicator';

    var name = document.createElement('span');
    name.className = 'ide-project-name';
    name.textContent = project.name;
    name.title = project.name;

    item.appendChild(indicator);
    item.appendChild(name);

    // Click handler for project selection.
    // Uses checkProjectSwitch to verify if a warning dialog should be shown.
    item.addEventListener('click', function(e) {
      var index = parseInt(this.getAttribute('data-index'), 10);
      executeInXojo('checkProjectSwitch', String(index));
      hideIDEProjectsPopup();
    });

    list.appendChild(item);
  }

  // Add a disconnect button at the bottom when connected.
  var disconnectBtn = document.createElement('button');
  disconnectBtn.className = 'ide-disconnect-button';
  disconnectBtn.textContent = 'Disconnect IDE';
  disconnectBtn.addEventListener('click', function() {
    executeInXojo('disconnectFromIDE');
    hideIDEProjectsPopup();
  });
  list.appendChild(disconnectBtn);
}

// ============================================================================
// PROJECT MISMATCH BANNER
// ============================================================================

/**
 * Shows the project mismatch banner when loading a conversation
 * that was created with a different project than currently connected.
 * Called from Xojo via ExecuteJavaScript.
 *
 * @param {string} projectName - The name of the project the conversation was created with.
 */
function showProjectMismatchBanner(projectName) {
  var banner = document.getElementById('project-mismatch-banner');
  var nameSpan = document.getElementById('mismatch-project-name');

  if (banner && nameSpan) {
    nameSpan.textContent = projectName;
    banner.classList.remove('hidden');
  }
}

/**
 * Hides the project mismatch banner.
 */
function hideProjectMismatchBanner() {
  var banner = document.getElementById('project-mismatch-banner');
  if (banner) {
    banner.classList.add('hidden');
  }
}

// ============================================================================
// COMPACTION
// ============================================================================
// Functions for handling conversation compaction when context usage is high.

/**
 * Shows the compaction dialog with usage information.
 * Called from Xojo when context usage exceeds the threshold.
 *
 * @param {number} usagePercent - The current context usage percentage (0-100).
 * @param {number} messagesToArchive - Number of messages that will be archived.
 */
function showCompactionDialog(usagePercent, messagesToArchive, isAutomatic) {
  var dialog = document.getElementById('compaction-dialog');
  var titleSpan = document.getElementById('compaction-title');
  var usageSpan = document.getElementById('compaction-usage');
  var countSpan = document.getElementById('compaction-count');

  if (dialog && usageSpan && countSpan) {
    usageSpan.textContent = usagePercent + '%';
    countSpan.textContent = messagesToArchive;

    // Update title based on how the dialog was triggered.
    if (titleSpan) {
      if (isAutomatic) {
        titleSpan.textContent = 'Context Usage High';
      } else {
        titleSpan.textContent = 'Compact Conversation';
      }
    }

    dialog.classList.remove('hidden');
  }
}

/**
 * Hides the compaction dialog.
 */
function hideCompactionDialog() {
  var dialog = document.getElementById('compaction-dialog');
  if (dialog) {
    dialog.classList.add('hidden');
  }
}

/**
 * Shows the compaction progress indicator.
 *
 * @param {string} status - The status text to display.
 */
function showCompactionProgress(status) {
  var progress = document.getElementById('compaction-progress');
  var statusSpan = document.getElementById('compaction-status');

  if (progress && statusSpan) {
    statusSpan.textContent = status;
    progress.classList.remove('hidden');
  }
}

/**
 * Hides the compaction progress indicator.
 */
function hideCompactionProgress() {
  var progress = document.getElementById('compaction-progress');
  if (progress) {
    progress.classList.add('hidden');
  }
}

/**
 * Shows a compaction marker in the conversation.
 * This indicates where compaction occurred and shows a summary of archived messages.
 *
 * @param {string} summary - The summary text of archived messages.
 * @param {number} archivedCount - Number of messages that were archived.
 */
function showCompactionMarker(summary, archivedCount) {
  var conversation = document.getElementById('conversation');
  if (!conversation) return;

  // Create the compaction marker.
  var marker = document.createElement('div');
  marker.className = 'compaction-marker';

  var markerDetails = document.createElement('details');
  markerDetails.className = 'compaction-details';

  var markerSummary = document.createElement('summary');
  markerSummary.className = 'compaction-summary';
  markerSummary.innerHTML =
    '<span class="compaction-icon">📋</span>' +
    '<span class="compaction-label">' + archivedCount + ' messages archived</span>';

  var markerContent = document.createElement('div');
  markerContent.className = 'compaction-content';
  markerContent.innerHTML = renderMarkdown(summary);

  markerDetails.appendChild(markerSummary);
  markerDetails.appendChild(markerContent);
  marker.appendChild(markerDetails);

  // Insert at the beginning of the conversation.
  if (conversation.firstChild) {
    conversation.insertBefore(marker, conversation.firstChild);
  } else {
    conversation.appendChild(marker);
  }

  scrollToBottom(true);
}

/**
 * Handles the user clicking the Compact button.
 */
function confirmCompaction() {
  executeInXojo('confirmCompaction');
}

/**
 * Handles the user clicking the Cancel button in the compaction dialog.
 */
function cancelCompaction() {
  hideCompactionDialog();
  executeInXojo('cancelCompaction');
}

/**
 * Sets the compaction mode state for the input area.
 * When compaction is active, input is disabled and the placeholder indicates progress.
 *
 * @param {boolean} enabled - Whether compaction mode is active.
 */
function setCompactionMode(enabled) {
  var textarea = document.getElementById('input-field');
  var sendButton = document.getElementById('send-button');
  var ideStatus = document.getElementById('ide-status');

  if (enabled) {
    // Entering compaction mode - disable everything.
    if (textarea) {
      textarea.disabled = true;
      textarea.placeholder = 'Compacting conversation...';
    }
    if (sendButton) {
      sendButton.disabled = true;
      sendButton.classList.remove('stop-mode');
      sendButton.textContent = 'Send';
    }
    if (ideStatus) {
      ideStatus.classList.add('disabled');
      hideIDEProjectsPopup();
    }
  } else {
    // Exiting compaction mode - restore normal state.
    if (textarea) {
      textarea.disabled = false;
      textarea.placeholder = 'Type a message...';
    }
    if (sendButton) {
      sendButton.disabled = false;
    }
    if (ideStatus) {
      ideStatus.classList.remove('disabled');
    }
  }
}

// ============================================================================
// IN-CONVERSATION SEARCH (Find Bar)
// ============================================================================

// Track find state.
var findMatches = [];
var currentMatchIndex = -1;

/**
 * Initialises find bar event handlers.
 */
function initFindHandlers() {
  var findInput = document.getElementById('find-input');
  var findBar = document.getElementById('find-bar');

  if (!findInput || !findBar) return;

  // Search on input.
  findInput.addEventListener('input', function() {
    findInConversation(this.value);
  });

  // Keyboard navigation.
  findInput.addEventListener('keydown', function(e) {
    if (e.key === 'Enter') {
      e.preventDefault();
      if (e.shiftKey) {
        navigateFindMatch(-1); // Previous.
      } else {
        navigateFindMatch(1);  // Next.
      }
    } else if (e.key === 'Escape') {
      closeFindBar();
    }
  });

  // Navigation buttons.
  var findPrev = document.getElementById('find-prev');
  var findNext = document.getElementById('find-next');
  var findClose = document.getElementById('find-close');

  if (findPrev) {
    findPrev.addEventListener('click', function() {
      navigateFindMatch(-1);
    });
  }

  if (findNext) {
    findNext.addEventListener('click', function() {
      navigateFindMatch(1);
    });
  }

  if (findClose) {
    findClose.addEventListener('click', closeFindBar);
  }
}

/**
 * Shows the find bar and focuses the input.
 * Called from Xojo via ExecuteJavaScript or by Cmd/Ctrl+F.
 */
function showFindBar() {
  var findBar = document.getElementById('find-bar');
  var findInput = document.getElementById('find-input');

  if (findBar && findInput) {
    findBar.classList.remove('hidden');
    findInput.focus();
    findInput.select();
  }
}

/**
 * Closes the find bar and clears all highlights.
 */
function closeFindBar() {
  var findBar = document.getElementById('find-bar');
  var findInput = document.getElementById('find-input');
  var findCount = document.getElementById('find-count');

  if (findBar) {
    findBar.classList.add('hidden');
  }

  clearFindHighlights();

  if (findInput) {
    findInput.value = '';
  }

  if (findCount) {
    findCount.textContent = '';
  }

  findMatches = [];
  currentMatchIndex = -1;
}

/**
 * Searches for text within the conversation and highlights matches.
 *
 * @param {string} query - The search query.
 */
function findInConversation(query) {
  clearFindHighlights();
  findMatches = [];
  currentMatchIndex = -1;

  var findCount = document.getElementById('find-count');

  if (!query || query.length < 1) {
    if (findCount) {
      findCount.textContent = '';
    }
    updateFindNavButtons();
    return;
  }

  // Search in message content and thinking content.
  var searchContainers = document.querySelectorAll('.message-content, .thinking-content');
  var escapedQuery = escapeRegexForFind(query);
  var regex = new RegExp('(' + escapedQuery + ')', 'gi');

  searchContainers.forEach(function(container) {
    highlightTextMatches(container, regex);
  });

  // Collect all match elements.
  findMatches = Array.from(document.querySelectorAll('mark.find-match'));

  // Update count display.
  updateFindCount();
  updateFindNavButtons();

  // Navigate to first match.
  if (findMatches.length > 0) {
    currentMatchIndex = 0;
    highlightCurrentMatch();
  }
}

/**
 * Walks the DOM and wraps matching text in <mark> elements.
 *
 * @param {HTMLElement} element - The container element to search within.
 * @param {RegExp} regex - The regex pattern to match.
 */
function highlightTextMatches(element, regex) {
  var walker = document.createTreeWalker(element, NodeFilter.SHOW_TEXT, null, false);
  var textNodes = [];

  while (walker.nextNode()) {
    if (walker.currentNode.textContent.match(regex)) {
      textNodes.push(walker.currentNode);
    }
  }

  textNodes.forEach(function(textNode) {
    var text = textNode.textContent;
    var parts = text.split(regex);

    if (parts.length > 1) {
      var fragment = document.createDocumentFragment();
      parts.forEach(function(part) {
        if (part.match(regex)) {
          var mark = document.createElement('mark');
          mark.className = 'find-match';
          mark.textContent = part;
          fragment.appendChild(mark);
        } else if (part) {
          fragment.appendChild(document.createTextNode(part));
        }
      });
      textNode.parentNode.replaceChild(fragment, textNode);
    }
  });
}

/**
 * Removes all find highlights from the conversation.
 */
function clearFindHighlights() {
  var marks = document.querySelectorAll('mark.find-match');
  marks.forEach(function(mark) {
    var parent = mark.parentNode;
    parent.replaceChild(document.createTextNode(mark.textContent), mark);
    parent.normalize(); // Merge adjacent text nodes.
  });
}

/**
 * Navigates to the next or previous match.
 *
 * @param {number} direction - 1 for next, -1 for previous.
 */
function navigateFindMatch(direction) {
  if (findMatches.length === 0) return;

  // Remove current highlight.
  if (currentMatchIndex >= 0 && findMatches[currentMatchIndex]) {
    findMatches[currentMatchIndex].classList.remove('current');
  }

  // Move to next/previous.
  currentMatchIndex += direction;
  if (currentMatchIndex >= findMatches.length) {
    currentMatchIndex = 0;
  }
  if (currentMatchIndex < 0) {
    currentMatchIndex = findMatches.length - 1;
  }

  highlightCurrentMatch();
}

/**
 * Highlights the current match and scrolls it into view.
 */
function highlightCurrentMatch() {
  if (currentMatchIndex < 0 || !findMatches[currentMatchIndex]) return;

  var match = findMatches[currentMatchIndex];
  match.classList.add('current');
  match.scrollIntoView({ behavior: 'smooth', block: 'center' });
  updateFindCount();
}

/**
 * Updates the find count display.
 */
function updateFindCount() {
  var countEl = document.getElementById('find-count');
  if (!countEl) return;

  if (findMatches.length === 0) {
    countEl.textContent = 'No results';
  } else {
    countEl.textContent = (currentMatchIndex + 1) + ' of ' + findMatches.length;
  }
}

/**
 * Updates the enabled state of the navigation buttons.
 */
function updateFindNavButtons() {
  var findPrev = document.getElementById('find-prev');
  var findNext = document.getElementById('find-next');

  var hasMatches = findMatches.length > 0;

  if (findPrev) {
    findPrev.disabled = !hasMatches;
  }
  if (findNext) {
    findNext.disabled = !hasMatches;
  }
}

/**
 * Escapes special regex characters in a string for find matching.
 *
 * @param {string} string - The string to escape.
 * @returns {string} The escaped string.
 */
function escapeRegexForFind(string) {
  return string.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
}

// ============================================================================
// INITIALISATION
// ============================================================================

// Initialise event handlers when the DOM is ready.
if (document.readyState === 'loading') {
  document.addEventListener('DOMContentLoaded', function() {
    initEventHandlers();
    initSidebarHandlers();
    initSearchHandlers();
    initFindHandlers();
  });
} else {
  // DOM is already ready.
  initEventHandlers();
  initSidebarHandlers();
  initSearchHandlers();
  initFindHandlers();
}
