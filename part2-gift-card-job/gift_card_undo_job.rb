class GiftCardUndoJob < ApplicationJob
    queue_as :normal_priority

    # 1. Job needs to have a limited retry or else it keeps retrying without engineering team able to step in and
    # make the necessary intervention
    # 2. Ideally we need to have known retryable errors like error 500 since thats external and it could be some downtime on
    # their end and it will fix itself after sometime
    # 3. Some errors aren't worth retrying like NotFound,  it means it doesnt exist so it needss to be reported asap
    # for engineering/product team investigation

    MAX_RETRIES = 3

    # Errors that usually clear up on their own (timeouts, dropped connections), so they're worth retrying.
    # Anything else, like a bug on our end, is not rescued: it fails right away and gets reported.
    # If GiftCardService raises its own error for an HTTP 500/502/503/504, add that class here too.
    RETRYABLE_ERRORS = [
      Timeout::Error, Net::OpenTimeout, Net::ReadTimeout,
      Errno::ECONNRESET, Errno::ECONNREFUSED, Errno::ETIMEDOUT, EOFError
    ].freeze

    def perform(site_id, transaction_id, remote_transaction_id, retry_count = 0)
      # check first if site, transaction id is valid/found, if not report to monitoring
      transaction = GiftCardTransaction.find_by(id: transaction_id)
      site = Site.find_by(id: site_id)

      if transaction.present? && site.present?
        undo_transaction(site, transaction, remote_transaction_id, retry_count)
      else
        ## Report to monitoring such as raygun, or send notifier to engineering team to 
        ## further investigate incorrect id if its deleted,missing etc. and why it was queued if it didnt
        ## exist. Just a placeholder since there is no actual monitoring requirement, but it can raygun, sentry etc.
      end
    end

    private

    def undo_transaction(site, transaction, remote_transaction_id, retry_count)
      # Dont do another refund if database shows its been refunded already so we dont refund twice.
      return if transaction.refunded?

      begin
        response = GiftCardService.new(
          site: site,
          card_number: transaction.card_number,
          remote_transaction_id: remote_transaction_id
        ).undo

        # Only an explicit "0" counts as success: nil, blank or unexpected values must never mark it refunded
        if response["ResponseCode"].to_s == "0"
          transaction.update_column(:refunded, true)
        else
          retry_undo(site.id, transaction.id, remote_transaction_id, retry_count)
        end
      rescue *RETRYABLE_ERRORS
        retry_undo(site.id, transaction.id, remote_transaction_id, retry_count)
      rescue StandardError => e
        ## Not worth retrying (e.g. NotFound): report e to monitoring such as raygun, or send notifier to
        ## engineering team right away for investigation. Placeholder, same as above.
      end
    end

    # Retries up to MAX_RETRIES times, then stops so the engineering team can step in
    def retry_undo(site_id, transaction_id, remote_transaction_id, retry_count)
      if retry_count < MAX_RETRIES
        GiftCardUndoJob.set(wait: 30.seconds).perform_later(site_id, transaction_id, remote_transaction_id, retry_count + 1)
      else
        ## Report to monitoring such as raygun, or send notifier to engineering team: the undo still failed
        ## after MAX_RETRIES retries, so the refund needs manual follow-up. Placeholder, same as above.
      end
    end
end
