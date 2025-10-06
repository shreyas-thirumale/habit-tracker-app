# Component Structure for Habit Tracker App

This document outlines the modular and reusable component structure implemented for the Flutter frontend of the Habit Tracker App, focusing on the refactored screens: `AgentChatScreen`, `AgentPromptScreen`, and `CoachSelectionScreen`.

## Shared Components

These components are designed for reusability across different features and screens of the application.

*   **`LoadingIndicatorScreen`**
    *   **Purpose**: Displays a full-screen circular progress indicator.
    *   **Location**: `frontend/lib/shared_components/loading_indicator_screen.dart`

*   **`ContinueButton`**
    *   **Purpose**: A standardized ElevatedButton for navigation or action, with customizable label, enabled state, and loading indicator.
    *   **Location**: `frontend/lib/shared_components/continue_button.dart`

*   **`ThemedImage`**
    *   **Purpose**: Displays an asset image with a fallback placeholder icon if the image fails to load.
    *   **Location**: `frontend/lib/shared_components/themed_image.dart`

## Agent Feature Components

Components specific to the Agent (AI Coach) feature.

### `AgentChatScreen`
*   **Purpose**: Main screen for interacting with the AI coach.
*   **Location**: `frontend/lib/features/agent/presentation/pages/agent_chat_screen.dart`

    *   **`ChatHeader`**
        *   **Purpose**: Displays the coach selection dropdown and a placeholder menu button.
        *   **Location**: `frontend/lib/features/agent/presentation/widgets/chat_header.dart`

    *   **`MessageList`**
        *   **Purpose**: Renders the list of chat messages, handling different message types and scrolling.
        *   **Location**: `frontend/lib/features/agent/presentation/widgets/message_list.dart`

    *   **`ChatMessageBubble`**
        *   **Purpose**: Displays a single chat message bubble, differentiating between user and assistant messages, including timestamp and typing indicator.
        *   **Location**: `frontend/lib/features/agent/presentation/widgets/chat_message_bubble.dart`

    *   **`MessageInput`**
        *   **Purpose**: Provides the text input field and send button for composing and sending messages.
        *   **Location**: `frontend/lib/features/agent/presentation/widgets/message_input.dart`

### `AgentPromptScreen`
*   **Purpose**: Screen for users to select their approach to a chosen goal.
*   **Location**: `frontend/lib/features/agent/presentation/pages/agent_prompt_screen.dart`

    *   **`PromptHeader`**
        *   **Purpose**: Displays the main title and subtitle for the prompt screen.
        *   **Location**: `frontend/lib/features/agent/presentation/widgets/prompt_header.dart`

    *   **`ApproachSelectionChips`**
        *   **Purpose**: Renders selectable `ChoiceChip` widgets for various approaches to a goal.
        *   **Location**: `frontend/lib/features/agent/presentation/widgets/approach_selection_chips.dart`

### `CoachSelectionScreen`
*   **Purpose**: Screen for users to choose their preferred AI coach.
*   **Location**: `frontend/lib/features/agent/presentation/pages/coach_selection_screen.dart`

    *   **`CoachSelectionHeader`**
        *   **Purpose**: Displays the main title and subtitle for the coach selection screen.
        *   **Location**: `frontend/lib/features/agent/presentation/widgets/coach_selection_header.dart`

    *   **`CoachGrid`**
        *   **Purpose**: Arranges multiple `CoachCard` widgets in a responsive grid.
        *   **Location**: `frontend/lib/features/agent/presentation/widgets/coach_grid.dart`

    *   **`CoachCard`**
        *   **Purpose**: Displays individual coach information (name, quote, icon) and handles selection, including a "Recommended" badge.
        *   **Location**: `frontend/lib/features/agent/presentation/widgets/coach_card.dart`

    *   **`CustomCoachInput`**
        *   **Purpose**: Provides a text input field for a user to enter a custom coach name.
        *   **Location**: `frontend/lib/features/agent/presentation/widgets/custom_coach_input.dart`

