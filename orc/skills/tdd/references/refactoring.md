# Refactor Candidates

After the tests pass, look in the code that this slice added or changed for:

- **Duplication** → Extract function/class
- **Long methods** → Break into private helpers (keep tests on public interface)
- **Shallow modules** → Combine or deepen
- **Feature envy** → Move logic to where data lives
- **Primitive obsession** → Introduce value objects

Report a problem in other code that the new code reveals. Do not change that code in this slice.
