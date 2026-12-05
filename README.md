# CirclePOS Candidate Challenge

Code for the parts of the challenge that involve code. Written answers (triage, trade-offs, reflection) are in the
challenge portal.

| Folder | Part | What's inside |
|---|---|---|
| [part1-isbn](part1-isbn) | 1. ISBN13 Check Digit in Ruby | `Isbn.full_isbn`: 12 digits in, full ISBN-13 out, with tests and its own README |
| [part2-gift-card-job](part2-gift-card-job) | 2. Backend Code Review and Safe Patch | The job as given (`.original`) and the patched version |
| [part3-endpoint](part3-endpoint) | 3. Build a Small Rails-Style Endpoint | `monthly_comparison` controller action, with tests |

## Requirements

Ruby 3.x. No gems needed: the tests use Minitest, which ships with Ruby.

## Run the tests

```
cd part1-isbn && ruby isbn_test.rb
cd part3-endpoint && ruby challenge_test.rb
```

Part 3 is a Rails-style snippet, not a full Rails app: the test stubs the few Rails pieces it uses and mocks the
store lookup and the service, so it runs with plain Ruby.

Part 2 is a code-review patch to a job from a larger Rails app, so it isn't runnable on its own.

To compare the original job with the patch:

```
diff part2-gift-card-job/gift_card_undo_job.rb.original part2-gift-card-job/gift_card_undo_job.rb
```
