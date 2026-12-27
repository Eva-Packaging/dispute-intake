
CREATE ROLE transaction_user LOGIN PASSWORD 'transaction_dev';
CREATE ROLE dispute_user LOGIN PASSWORD 'dispute_dev';
CREATE ROLE notification_user LOGIN PASSWORD 'notification_dev';

CREATE SCHEMA transactions AUTHORIZATION transaction_user;
CREATE SCHEMA disputes AUTHORIZATION dispute_user;
CREATE SCHEMA notifications AUTHORIZATION notification_user;

ALTER ROLE transaction_user SET search_path TO transactions;
ALTER ROLE dispute_user SET search_path TO disputes;
ALTER ROLE notification_user SET search_path TO notifications;
