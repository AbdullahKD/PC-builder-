# PC Build Advisor

A web-based tool to analyze PC builds for compatibility and bottlenecks, powered by a Prolog logic engine.

## Prerequisites

- **SWI-Prolog**: Required for the backend logic server.
  - macOS: `brew install swi-prolog`
  - Windows/Linux: Download from [swi-prolog.org](https://www.swi-prolog.org/Download.html)

## How to Run

1.  **Start the Backend Server**
    Open a terminal in the project directory and run:
    ```bash
    swipl -s server.pl -g "start_server(8080)"
    ```
    You should see a message indicating the server started at `http://localhost:8080/`.

2.  **Open the Application**
    Open the `index.html` file in your web browser.
    ```bash
    open index.html
    ```

3.  **Use the Advisor**
    - Select your components (CPU, GPU, etc.)
    - Click "Analyze Build" to get performance scores and recommendations.

## Troubleshooting

- **"Error connecting to server"**: Ensure the Prolog server is running in the terminal.
- **Port already in use**: If port 8080 is busy, kill the existing process:
    ```bash
    lsof -ti:8080 | xargs kill -9
    ```
