;; Clinical Research Adverse Event Expedited Reporting Coordinator
;; Trial safety platform for identifying serious adverse events and coordinating urgent regulatory submissions

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-unauthorized (err u100))
(define-constant err-not-found (err u101))
(define-constant err-invalid-severity (err u102))
(define-constant err-already-submitted (err u103))
(define-constant err-event-closed (err u104))
(define-constant err-invalid-causality (err u105))
(define-constant err-subject-not-found (err u106))

;; Severity constants
(define-constant severity-mild u1)
(define-constant severity-moderate u2)
(define-constant severity-severe u3)
(define-constant severity-life-threatening u4)
(define-constant severity-death u5)

;; Causality constants
(define-constant causality-unrelated u1)
(define-constant causality-unlikely u2)
(define-constant causality-possible u3)
(define-constant causality-probable u4)
(define-constant causality-definite u5)

;; Event status constants
(define-constant status-ongoing u1)
(define-constant status-resolved u2)
(define-constant status-fatal u3)
(define-constant status-unknown u4)

;; Data Variables
(define-data-var event-nonce uint u0)
(define-data-var subject-nonce uint u0)
(define-data-var submission-nonce uint u0)
(define-data-var total-serious-events uint u0)
(define-data-var total-deaths uint u0)

;; Data Maps

;; Subject enrollment
(define-map subjects
  uint
  {
    subject-number: (string-ascii 50),
    enrolled-by: principal,
    enrollment-date: uint,
    is-active: bool,
    total-events: uint
  }
)

;; Adverse event records
(define-map adverse-events
  uint
  {
    subject-id: uint,
    reported-by: principal,
    report-date: uint,
    event-term: (string-ascii 200),
    severity: uint,
    onset-date: uint,
    resolution-date: (optional uint),
    is-serious: bool,
    status: uint,
    outcome: (optional (string-ascii 200))
  }
)

;; Causality assessments
(define-map causality-assessments
  uint
  {
    event-id: uint,
    assessed-by: principal,
    assessment-date: uint,
    causality: uint,
    rationale: (string-ascii 500)
  }
)

;; Regulatory submissions
(define-map regulatory-submissions
  uint
  {
    event-id: uint,
    regulator: (string-ascii 50),
    submission-id: (string-ascii 100),
    submitted-by: principal,
    submission-date: uint,
    is-initial: bool,
    is-follow-up: bool
  }
)

;; Sponsor notifications
(define-map sponsor-notifications
  { event-id: uint, notification-number: uint }
  {
    notified-by: principal,
    notification-date: uint,
    notification-content: (string-ascii 500),
    acknowledgment-date: (optional uint),
    acknowledgment-by: (optional principal)
  }
)

;; Subject event history
(define-map subject-event-history
  uint
  { event-ids: (list 100 uint), serious-event-count: uint }
)

;; Event submission tracking
(define-map event-submissions
  uint
  { submission-ids: (list 20 uint), notification-count: uint }
)

;; Private Functions

(define-private (is-valid-severity (severity uint))
  (or
    (is-eq severity severity-mild)
    (is-eq severity severity-moderate)
    (is-eq severity severity-severe)
    (is-eq severity severity-life-threatening)
    (is-eq severity severity-death)
  )
)

(define-private (is-valid-causality (causality uint))
  (or
    (is-eq causality causality-unrelated)
    (is-eq causality causality-unlikely)
    (is-eq causality causality-possible)
    (is-eq causality causality-probable)
    (is-eq causality causality-definite)
  )
)

(define-private (is-valid-status (status uint))
  (or
    (is-eq status status-ongoing)
    (is-eq status status-resolved)
    (is-eq status status-fatal)
    (is-eq status status-unknown)
  )
)

;; Public Functions

;; Enroll a subject in the trial
(define-public (enroll-subject (subject-number (string-ascii 50)))
  (let ((subject-id (+ (var-get subject-nonce) u1)))
    (asserts! (is-eq tx-sender contract-owner) err-unauthorized)
    (map-set subjects subject-id
      {
        subject-number: subject-number,
        enrolled-by: tx-sender,
        enrollment-date: block-height,
        is-active: true,
        total-events: u0
      }
    )
    (var-set subject-nonce subject-id)
    (map-set subject-event-history subject-id
      { event-ids: (list), serious-event-count: u0 }
    )
    (ok subject-id)
  )
)

;; Report an adverse event
(define-public (report-adverse-event 
    (subject-id uint) 
    (event-term (string-ascii 200))
    (severity uint)
    (onset-date uint)
    (is-serious bool))
  (let 
    (
      (event-id (+ (var-get event-nonce) u1))
      (subject (unwrap! (map-get? subjects subject-id) err-subject-not-found))
    )
    (asserts! (is-valid-severity severity) err-invalid-severity)
    (asserts! (get is-active subject) err-subject-not-found)
    (map-set adverse-events event-id
      {
        subject-id: subject-id,
        reported-by: tx-sender,
        report-date: block-height,
        event-term: event-term,
        severity: severity,
        onset-date: onset-date,
        resolution-date: none,
        is-serious: is-serious,
        status: status-ongoing,
        outcome: none
      }
    )
    (var-set event-nonce event-id)
    ;; Update subject event count
    (map-set subjects subject-id
      (merge subject { total-events: (+ (get total-events subject) u1) })
    )
    ;; Update subject history
    (let 
      (
        (history (default-to
          { event-ids: (list), serious-event-count: u0 }
          (map-get? subject-event-history subject-id)
        ))
      )
      (map-set subject-event-history subject-id
        {
          event-ids: (unwrap! (as-max-len? (append (get event-ids history) event-id) u100) err-not-found),
          serious-event-count: (if is-serious (+ (get serious-event-count history) u1) (get serious-event-count history))
        }
      )
    )
    ;; Initialize submission tracking
    (map-set event-submissions event-id
      { submission-ids: (list), notification-count: u0 }
    )
    ;; Update global stats
    (if is-serious
      (var-set total-serious-events (+ (var-get total-serious-events) u1))
      true
    )
    (if (is-eq severity severity-death)
      (var-set total-deaths (+ (var-get total-deaths) u1))
      true
    )
    (ok event-id)
  )
)

;; Assess causality for an event
(define-public (assess-causality
    (event-id uint)
    (causality uint)
    (rationale (string-ascii 500)))
  (let ((event (unwrap! (map-get? adverse-events event-id) err-not-found)))
    (asserts! (is-valid-causality causality) err-invalid-causality)
    (asserts! (not (is-eq (get status event) status-fatal)) err-event-closed)
    (map-set causality-assessments event-id
      {
        event-id: event-id,
        assessed-by: tx-sender,
        assessment-date: block-height,
        causality: causality,
        rationale: rationale
      }
    )
    (ok true)
  )
)

;; Update event status
(define-public (update-event-status
    (event-id uint)
    (new-status uint)
    (resolution-date (optional uint))
    (outcome (optional (string-ascii 200))))
  (let ((event (unwrap! (map-get? adverse-events event-id) err-not-found)))
    (asserts! (is-valid-status new-status) err-invalid-severity)
    (map-set adverse-events event-id
      (merge event {
        status: new-status,
        resolution-date: resolution-date,
        outcome: outcome
      })
    )
    (ok true)
  )
)

;; Submit to regulator
(define-public (submit-to-regulator
    (event-id uint)
    (regulator (string-ascii 50))
    (submission-id (string-ascii 100))
    (submission-date uint)
    (is-initial bool)
    (is-follow-up bool))
  (let 
    (
      (event (unwrap! (map-get? adverse-events event-id) err-not-found))
      (sub-id (+ (var-get submission-nonce) u1))
    )
    (map-set regulatory-submissions sub-id
      {
        event-id: event-id,
        regulator: regulator,
        submission-id: submission-id,
        submitted-by: tx-sender,
        submission-date: submission-date,
        is-initial: is-initial,
        is-follow-up: is-follow-up
      }
    )
    (var-set submission-nonce sub-id)
    ;; Update event submission tracking
    (let 
      (
        (tracking (default-to
          { submission-ids: (list), notification-count: u0 }
          (map-get? event-submissions event-id)
        ))
      )
      (map-set event-submissions event-id
        (merge tracking {
          submission-ids: (unwrap! (as-max-len? (append (get submission-ids tracking) sub-id) u20) err-not-found)
        })
      )
    )
    (ok sub-id)
  )
)

;; Notify sponsor
(define-public (notify-sponsor
    (event-id uint)
    (notification-content (string-ascii 500))
    (notification-date uint))
  (let 
    (
      (event (unwrap! (map-get? adverse-events event-id) err-not-found))
      (tracking (default-to
        { submission-ids: (list), notification-count: u0 }
        (map-get? event-submissions event-id)
      ))
      (notification-num (+ (get notification-count tracking) u1))
    )
    (map-set sponsor-notifications
      { event-id: event-id, notification-number: notification-num }
      {
        notified-by: tx-sender,
        notification-date: notification-date,
        notification-content: notification-content,
        acknowledgment-date: none,
        acknowledgment-by: none
      }
    )
    ;; Update notification count
    (map-set event-submissions event-id
      (merge tracking { notification-count: notification-num })
    )
    (ok notification-num)
  )
)

;; Record sponsor acknowledgment
(define-public (record-acknowledgment
    (event-id uint)
    (notification-number uint)
    (acknowledgment-date uint))
  (let 
    (
      (notification (unwrap! 
        (map-get? sponsor-notifications { event-id: event-id, notification-number: notification-number }) 
        err-not-found
      ))
    )
    (map-set sponsor-notifications
      { event-id: event-id, notification-number: notification-number }
      (merge notification {
        acknowledgment-date: (some acknowledgment-date),
        acknowledgment-by: (some tx-sender)
      })
    )
    (ok true)
  )
)

;; Mark event as resolved
(define-public (mark-event-resolved
    (event-id uint)
    (resolution-date uint)
    (outcome (string-ascii 200)))
  (let ((event (unwrap! (map-get? adverse-events event-id) err-not-found)))
    (map-set adverse-events event-id
      (merge event {
        status: status-resolved,
        resolution-date: (some resolution-date),
        outcome: (some outcome)
      })
    )
    (ok true)
  )
)

;; Deactivate subject
(define-public (deactivate-subject (subject-id uint))
  (let ((subject (unwrap! (map-get? subjects subject-id) err-subject-not-found)))
    (asserts! (is-eq tx-sender contract-owner) err-unauthorized)
    (map-set subjects subject-id
      (merge subject { is-active: false })
    )
    (ok true)
  )
)

;; Read-Only Functions

;; Get adverse event details
(define-read-only (get-adverse-event (event-id uint))
  (map-get? adverse-events event-id)
)

;; Get subject details
(define-read-only (get-subject (subject-id uint))
  (map-get? subjects subject-id)
)

;; Get causality assessment
(define-read-only (get-causality-assessment (event-id uint))
  (map-get? causality-assessments event-id)
)

;; Get regulatory submission
(define-read-only (get-regulatory-submission (submission-id uint))
  (map-get? regulatory-submissions submission-id)
)

;; Get sponsor notification
(define-read-only (get-sponsor-notification (event-id uint) (notification-number uint))
  (map-get? sponsor-notifications { event-id: event-id, notification-number: notification-number })
)

;; Get subject event history
(define-read-only (get-subject-event-history (subject-id uint))
  (map-get? subject-event-history subject-id)
)

;; Get event submission tracking
(define-read-only (get-event-submissions (event-id uint))
  (map-get? event-submissions event-id)
)

;; Get safety statistics
(define-read-only (get-safety-statistics)
  (ok {
    total-events: (var-get event-nonce),
    total-serious-events: (var-get total-serious-events),
    total-deaths: (var-get total-deaths),
    total-subjects: (var-get subject-nonce),
    total-submissions: (var-get submission-nonce)
  })
)

;; Check if event requires expedited reporting (serious events)
(define-read-only (requires-expedited-reporting (event-id uint))
  (match (map-get? adverse-events event-id)
    event (ok (get is-serious event))
    (err err-not-found)
  )
)

