# ISBN-13 Check Digit

Takes the first 12 digits of an ISBN-13, calculates the check digit, and returns the full 13-digit ISBN.

```ruby
require_relative "isbn"

Isbn.full_isbn("978014300723")     # => "9780143007234"  (the task's example)
Isbn.full_isbn("978031036890")     # => "9780310368908"
Isbn.full_isbn("978-0-310-36890")  # => "9780310368908"
Isbn.check_digit("978014300723")   # => 4
Isbn.full_isbn("12345")            # => ArgumentError: expected 12 digits, got "12345"
```

## Requirements

Ruby 3.x. No gems needed: the tests use Minitest, which ships with Ruby.

## Run the tests

```
ruby isbn_test.rb
```

## How it works

1. **Normalize:** hyphens and spaces are removed. If what's left isn't exactly 12 digits, it raises `ArgumentError`.
2. **Weight and sum:** each digit is multiplied by its weight, alternating 1, 3, 1, 3, ..., and the results are added up.
3. **Check digit:** `(10 - sum % 10) % 10`. This is the task's "take mod 10, subtract from 10, and if the
   result is 10 make it 0" written as one expression: the final `% 10` is the "make it 0" step.
4. **Result:** the 12 digits followed by the check digit.

The task's example, `978014300723`:

```
digits:   9  7  8  0  1  4  3  0  0  7  2  3
weights:  1  3  1  3  1  3  1  3  1  3  1  3
products: 9 21  8  0  1 12  3  0  0 21  2  9   -> sum = 86
check digit = (10 - 86 % 10) % 10 = (10 - 6) % 10 = 4   -> 9780143007234
```

To verify it yourself:

```
ruby -r ./isbn -e 'puts Isbn.full_isbn("978014300723")'   # prints 9780143007234
```

## Edge cases and reasoning

| Case | Example | Result | Why |
|---|---|---|---|
| Check digit is 0 | `978020000000` | `9780200000000` | When the sum is already a multiple of 10, `10 - 0` is 10. The final `% 10` turns it into 0. It's the easiest bug to miss, so it has its own test. |
| Hyphens and spaces | `978-0-310-36890` | `9780310368908` | ISBNs are usually printed with hyphens, and where they go varies by publisher, so they're stripped rather than checked. |
| Integer input | `978031036890` | `9780310368908` | Converted with `to_s`, so a number works. Limitation: an Integer drops leading zeros, so strings are the safe input. ISBNs are identifiers, not numbers. |
| Too short or too long | 11 or 13 digits | `ArgumentError` | Without exactly 12 digits there's no check digit to calculate. A 13-digit input probably means a full ISBN was passed by mistake; raising makes that visible instead of quietly using the first 12. |
| Letters, including `X` | `97803103689X` | `ArgumentError` | ISBN-10 can end in X, but ISBN-13 is digits only. |
| Format suffix | `978006347882E` | `ArgumentError` | Real product data sometimes adds format codes. Guessing which characters to drop could produce a wrong ISBN that looks valid. |
| Text after the ISBN | `978037441813  SPANISH EDITION` | `ArgumentError` | Feeds and spreadsheets mix notes into the ISBN field. Pulling out the digits could silently produce a wrong ISBN, so the caller cleans the data. |
| Blank or nil | `""`, `nil` | `ArgumentError` | A clear error naming the bad value beats a confusing crash later on. |

## Design decisions

- **Raise instead of returning `nil` or `false`.** The method promises a full ISBN. If it can't build one, the caller should know right away rather than pass a `nil` along.
- **No 978/979 prefix check.** The task asks for the exact algorithm, which doesn't check the prefix, so any 12 digits get a check digit. A stricter version could reject other prefixes.
- **`normalize` is private.** The public interface is just `full_isbn` and `check_digit`, so the cleanup can change without affecting callers.
- **Named constants** (`LENGTH`, `WEIGHTS`) instead of magic numbers, so the rules are readable in one place.

**Possible next steps:** accept Unicode dashes and non-breaking spaces (common when ISBNs are pasted from Word or a web page) and trailing newlines. These are rejected today.

## What makes code easy (or hard) to maintain

I fold in multiple concepts on what I consider a good architecture, such as SOLID principles, as guidelines, not hard rules. I also prefer to write simpler code, separating services instead of one bloated method. I believe in writing good comments as a guide for myself or other devs when looking at the code down the line.

I have non-negotiables in good code hygiene, such as never hardcoding keys or secrets, and never having the mindset of "as long as it runs".

Each method needs to have a clear purpose and a single responsibility if possible, and should only call other methods and services that do the same. Variable naming needs to be clear, readable, and easy to understand and trace.

What usually makes code hard to maintain is the opposite: large methods doing many things at once, unclear names, logic copied in several places, and no tests, so nobody can change it with confidence.


## AI assistance

AI is part of my normal process, used to move faster, never to replace review:

- **Tests:** AI helped draft the test cases and review edge cases.
- **README:** AI helped draft this README.

Everything AI produced was reviewed and approved by me before it went in. The solution, the design decisions
and the edge-case choices are mine.

**Prior experience:** I've worked on ISBN validation in a previous role, which is closely related to this
task. I drew on that experience as a reference, mainly for which real-world edge cases matter (format
suffixes, notes mixed into the ISBN field). No business code or proprietary data from that work is included
here: all code, test data and examples in this repo were written for this exercise or use public book ISBNs.
