# Server push readiness (Stage 5) — honest status

## What works today (in-app, no server)

- FCM token is stored on the user document (`users/{uid}.fcmToken`,
  refreshed on sign-in, cleared on sign-out) by
  `lib/core/notifications/push_notification_service.dart`.
- The app receives and displays push messages when one is sent
  from the Firebase console (foreground via local notifications).
- Admin order-status and courier updates now write an in-app
  notification entry immediately to `users/{uid}/notifications`
  (`type: order_status` / `courier_update`), so the customer's
  notifications center and bell badge update live from Firestore.
  The derived-from-orders center remains as fallback.

## What true server push still needs (not faked)

Sending a push from the app itself is not possible safely: it
requires FCM server credentials, which must never ship in the
client. A trusted sender is required, one of:

1. A Cloud Function (needs the Blaze plan — paid, owner decision;
   the project is on Spark $0 today) triggered on
   `orders/{orderId}` status/courier changes, reading
   `users/{uid}.fcmToken` and sending via FCM HTTP v1.
2. A small owner-run server/cron with a Firebase service account
   doing the same (free-tier hosting is the owner's choice).

Either sender can consume the exact fields already written:
order `status`, `courierStatus`, `courierEtaAt`, and the
notification documents above. No app change is needed when the
sender is added, beyond deep-link handling if desired.

Until then: in-app notifications are the delivered channel, and
the Firebase console can send manual campaigns to the stored
tokens.
