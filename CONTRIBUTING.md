# Contributing to the Turtle Exchange

Want to share a turtle script with the Drawfinity community? Submit a pull request!

## How to Add a Script

1. **Fork this repository** and clone it locally.

2. **Create a folder** for your script inside `scripts/`:
   ```
   scripts/your-script-name/
   ├── your-script-name.lua    # Your Lua turtle script
   └── metadata.json           # Script metadata
   ```

3. **Write your script** as a `.lua` file. The Drawfinity turtle API includes:
   - Movement: `forward(n)`, `backward(n)`, `left(angle)`, `right(angle)`, `goto_pos(x, y)`, `home()`
   - Pen control: `penup()`, `pendown()`, `pencolor(r, g, b)` or `pencolor("#hex")`, `penwidth(w)`, `penopacity(o)`
   - Queries: `position()`, `heading()`, `isdown()`
   - Misc: `speed(n)`, `clear()`, `sleep(ms)`, `print(...)`
   - Full Lua 5.4 standard library (including `math`)

4. **Create `metadata.json`** with this format:
   ```json
   {
     "title": "Your Script Title",
     "description": "A short description of what the script draws",
     "author": "your-name",
     "tags": ["tag1", "tag2"]
   }
   ```

5. **Add your script to `index.json`** at the repo root:
   ```json
   {
     "id": "your-script-name",
     "title": "Your Script Title",
     "description": "A short description of what the script draws",
     "author": "your-name",
     "tags": ["tag1", "tag2"],
     "path": "scripts/your-script-name"
   }
   ```

6. **Open a pull request** with your changes.

## Guidelines

- Use a descriptive folder name in kebab-case (e.g., `golden-spiral`, `hexagon-grid`)
- The `.lua` filename should match the folder name
- Keep descriptions concise (one sentence)
- Add relevant tags to help people find your script
- Test your script in Drawfinity before submitting
- Scripts should complete in a reasonable time (avoid infinite loops)
