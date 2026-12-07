                  Internet
                     |
               DNS / Domain
                     |
                Ubuntu VPS
                     |
        +------------+------------+
        |            |            |
      Postfix     Dovecot      Rspamd
       SMTP         IMAP       Filtering
        |            |            |
        +------------+------------+
                     |
                Maildir Storage
                     |
                Email Clients
              Outlook / Gmail