# Every control

The user found buttons that did nothing when clicked, because another layer lay over them. Tests that send a message
directly don't notice that. So one test now uses the whole app with the pointer.

## The walk

`packages/app/controls_tests.blood` opens a window with the pretend world and clicks everything that it finds, each
control once, by the shortest way there. On every screen it checks:

- **Nothing is covered.** Each control in front of the last menu or question gets the click at its middle. Controls that only show under the pointer count too. A few things may lie over others: the search bar, "Jump to latest", and the panels in a window that is too narrow for them.
- **The keyboard is somewhere.** After each click some control has it.
- **No two things share a name.** `ui` takes one for the other. On the page About, a heading and the row of buttons below it were both called `data`, so "Show in Finder" did nothing once the pointer was on it.

`Win.click` in the tests moves the pointer onto the button first, as a mouse does, and then checks the names too. Before that, tests clicked those buttons without noticing anything.

With the text of an open file drawn over its buttons again, as in the version that the user tested, the short walk names those buttons: "Folders", the changes, "▾" and "✕".

A short walk is part of `scripts/check.sh`. The long one is for changes to many screens:

```sh
scripts/every-control.sh
```

It takes about ten minutes. A plain `blood test` skips these walks: without `--release` they take hours.

It also lists clicks after which nothing changed. That is right for some, such as a field that has the keyboard already, so the list is only for reading.

It covers the conversation, a narrow window, a new thread, an open file, the terminals, both expanded, settings, reports, the archive, the searches, pictures, a PDF, a comparison, the first start and the machines, with adding a project, the form, what ssh asks, updates, and a machine that is off or busy. The long walk also clicks with the right button in the window of one machine.

It can't reach what isn't a click: dragging, scrolling, keys, and what the system itself shows. Those have tests of their own.

## Where the keyboard goes

One rule in `packages/app/keyboard.blood` counts for the whole window, in place of a line at every button:

1. A menu or question that opens takes the keyboard. A question starts at the answer that changes nothing.
2. When it closes, the keyboard goes back to where it was: the button that opened it, if that was reached with the keyboard, or else the text that the user was typing in.
3. When the button or field with the keyboard vanishes, it goes back to that text too.
4. If the text is gone, it goes to the message box, the panel in its place, or a harmless button at the top of the page.

It never goes to another button by itself, because Enter may still be held down.

There is one exception. When the last terminal ends by itself, the keyboard stays nowhere until the user chooses a place. They may be typing a password, or a command that Enter would send to a model.

When another machine is shown, what was known about the keyboard is forgotten, so it belongs to the screens that are shown.

Whoever adds a menu or question adds a line for it to `State.layer()`, or to `State.layer_over()` in `packages/app/servers` if it belongs to all machines. Without it, the walk finds that the keyboard is lost.

Only the platform knows where the keyboard is, so the window asks the rule after each turn.
