# Agent Guidelines for Zig Raylib Playground

## Documentation available via MCP
- **Svelte 5**: MCP Server - For Svelte 5 runes, components, migration patterns, etc.
- **Zig Analysis**: MCP Server - For optimizing Zig code, analyzing complexity, generating build files, etc.
- **Zig Docs MCP Server**: For searching Zig standard library and builtin functions
- **Context7**: For fetching up-to-date library documentation

## Build Commands
- **Build project**: `zig build`
- **Run project**: `zig build run`
- **Clean build**: Remove `zig-out/` directory
- **Web build**: `zig build -Dtarget=wasm32-emscripten` (requires Emscripten)

## Test Commands
- No test framework currently configured
- For unit tests, add `test {}` blocks to .zig files and run `zig test`

## Code Style Guidelines

### Naming Conventions
- **Functions**: snake_case (e.g., `rndVec`, `flipSpeed`, `doUpdates`)
- **Structs/Types**: camelCase (e.g., `flyText`)
- **Variables/Fields**: camelCase (e.g., `position`, `speed`, `fontSize`)
- **Constants**: SCREAMING_SNAKE_CASE when appropriate
- **Files**: snake_case.zig

### Imports and Dependencies
- Use `const std = @import("std");` for standard library
- Import external libraries with descriptive names: `const rl = @import("raylib");`
- Group imports at the top of files

### Error Handling
- Use `!` return types for functions that can fail
- Use `try` for error propagation
- Use `catch` for error handling
- Use `defer` for cleanup operations

### Code Structure
- Use `//****************************************` for major section comments
- Use `//` for inline comments
- Group related functions together
- Use labeled blocks (`blk:`) for complex expressions

### Types and Memory
- Prefer explicit types over `var` when possible
- Use `const` for immutable variables
- Use arrays with known sizes when possible
- Initialize structs with field names for clarity

### Debugging
- Use `std.debug.print` for debug output with format strings
- Include relevant context in debug messages
- Remove debug prints before production

### Raylib Integration
- Initialize systems in correct order (window, audio, etc.)
- Use `defer` for proper cleanup
- Handle resource loading failures
- Use appropriate coordinate systems and units</content>
<parameter name="filePath">AGENTS.md