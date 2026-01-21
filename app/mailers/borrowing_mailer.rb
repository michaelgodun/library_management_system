class BorrowingMailer < ApplicationMailer
  def reminder_email
    @borrowing = params[:borrowing]
    @type = params[:reminder_type]

    subject = if @type == "due_date"
                "URGENT: Your book is due today!"
              else
                "Reminder: 3 days until book return"
              end

    mail(to: @borrowing.user.email, subject: subject)
  end
end