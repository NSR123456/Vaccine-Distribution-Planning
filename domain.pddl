
(define (domain vaccine-distribution)

  (:requirements
    :adl
    :typing
    :conditional-effects
    :derived-predicates
    :action-costs
  )

  (:types
    location
    vehicle
    vaccine-package
  )

  (:predicates

    ; Vehicle and location
    (at ?v - vehicle ?l - location)
    (connected ?from - location ?to - location)
    (remote-char ?l - location)
    (route-blocked ?from - location ?to - location)
    (boat-broken ?v - vehicle)
    (repair-station ?l - location)

    ; Route cost categories
    (cheap-route ?from - location ?to - location)
    (medium-route ?from - location ?to - location)
    (expensive-route ?from - location ?to - location)

    ; Vaccine packages
    (package-at ?p - vaccine-package ?l - location)
    (loaded ?p - vaccine-package ?v - vehicle)
    (required ?p - vaccine-package)
    (destination ?p - vaccine-package ?l - location)
    (delivered ?p - vaccine-package)

    ; Cold-chain equipment and protection
    (cold-box-equipped ?v - vehicle)
    (insulated-carrier ?v - vehicle)
    (protected ?p - vaccine-package)
    (in-transit ?p - vaccine-package)

    ; Derived predicate
    (ready-for-delivery
      ?p - vaccine-package
      ?v - vehicle
      ?l - location
    )
  )

  ; Action cost function
  (:functions
    (total-cost) - number
  )

  ; Derived predicate definition
  (:derived
    (ready-for-delivery
      ?p - vaccine-package
      ?v - vehicle
      ?l - location
    )
    (and
      (loaded ?p ?v)
      (protected ?p)
      (in-transit ?p)
      (at ?v ?l)
      (destination ?p ?l)
    )
  )

  ; ACTION 1: REPAIR BOAT
  ; Cost = 8

  (:action repair-boat

    :parameters
      (?v - vehicle
       ?l - location)

    :precondition
      (and
        (at ?v ?l)
        (repair-station ?l)
        (boat-broken ?v)
      )

    :effect
      (and
        (not (boat-broken ?v))
        (increase (total-cost) 8)
      )
  )

  ; ACTION 2: LOAD VACCINE
  ; Cost = 1

  (:action load-vaccine

    :parameters
      (?v - vehicle
       ?p - vaccine-package
       ?l - location)

    :precondition
      (and
        (at ?v ?l)
        (package-at ?p ?l)
        (not (boat-broken ?v))

        ; Cold box OR insulated carrier
        (or
          (cold-box-equipped ?v)
          (insulated-carrier ?v)
        )

        ; Package must not already be delivered or loaded
        (not
          (or
            (delivered ?p)
            (loaded ?p ?v)
          )
        )
      )

    :effect
      (and
        (not (package-at ?p ?l))
        (loaded ?p ?v)

        (increase (total-cost) 1)
      )
  )

  ; ACTION 3: PROTECT VACCINE
  ; Cost = 2 per package

  (:action protect-vaccine

    :parameters
      (?v - vehicle
       ?p - vaccine-package)

    :precondition
      (and
        (loaded ?p ?v)
        (not (protected ?p))
        (not (delivered ?p))
        (not (in-transit ?p))
        (not (boat-broken ?v))

        ; Cold-chain equipment is required
        (or
          (cold-box-equipped ?v)
          (insulated-carrier ?v)
        )
      )

    :effect
      (and

        ; Protect using cold box
        (when
          (cold-box-equipped ?v)
          (protected ?p)
        )

        ; Protect using insulated carrier
        (when
          (insulated-carrier ?v)
          (protected ?p)
        )

        (increase (total-cost) 2)
      )
  )

  ; ACTION 4: MOVE THROUGH CHEAP ROUTE
  ; Cost = 2

  (:action move-cheap

    :parameters
      (?v - vehicle
       ?from - location
       ?to - location)

    :precondition
      (and
        (at ?v ?from)
        (connected ?from ?to)
        (cheap-route ?from ?to)
        (not
          (or
            (route-blocked ?from ?to)
            (boat-broken ?v)
          )
        )

        ; Remote destinations require cold-chain equipment
        (imply
          (remote-char ?to)
          (or
            (cold-box-equipped ?v)
            (insulated-carrier ?v)
          )
        )

        ; At least one loaded and protected vaccine
        (exists
          (?p - vaccine-package)
          (and
            (loaded ?p ?v)
            (protected ?p)
          )
        )
      )

    :effect
      (and
        (not (at ?v ?from))
        (at ?v ?to)

        ; All loaded packages become in transit
        (forall
          (?p - vaccine-package)
          (when
            (loaded ?p ?v)
            (in-transit ?p)
          )
        )

        (increase (total-cost) 2)
      )
  )

  ; ACTION 5: MOVE THROUGH MEDIUM ROUTE
  ; Cost = 5

  (:action move-medium

    :parameters
      (?v - vehicle
       ?from - location
       ?to - location)

    :precondition
      (and
        (at ?v ?from)
        (connected ?from ?to)
        (medium-route ?from ?to)
        (not
          (or
            (route-blocked ?from ?to)
            (boat-broken ?v)
          )
        )

        (imply
          (remote-char ?to)
          (or
            (cold-box-equipped ?v)
            (insulated-carrier ?v)
          )
        )

        (exists
          (?p - vaccine-package)
          (and
            (loaded ?p ?v)
            (protected ?p)
          )
        )
      )

    :effect
      (and
        (not (at ?v ?from))
        (at ?v ?to)

        (forall
          (?p - vaccine-package)
          (when
            (loaded ?p ?v)
            (in-transit ?p)
          )
        )

        (increase (total-cost) 5)
      )
  )

  ; ACTION 6: MOVE THROUGH EXPENSIVE ROUTE
  ; Cost = 8

  (:action move-expensive

    :parameters
      (?v - vehicle
       ?from - location
       ?to - location)

    :precondition
      (and
        (at ?v ?from)
        (connected ?from ?to)
        (expensive-route ?from ?to)
        (not
          (or
            (route-blocked ?from ?to)
            (boat-broken ?v)
          )
        )

        (imply
          (remote-char ?to)
          (or
            (cold-box-equipped ?v)
            (insulated-carrier ?v)
          )
        )

        (exists
          (?p - vaccine-package)
          (and
            (loaded ?p ?v)
            (protected ?p)
          )
        )
      )

    :effect
      (and
        (not (at ?v ?from))
        (at ?v ?to)

        (forall
          (?p - vaccine-package)
          (when
            (loaded ?p ?v)
            (in-transit ?p)
          )
        )

        (increase (total-cost) 8)
      )
  )

  ; ACTION 7: DELIVER VACCINE
  ; Cost = 1 per package

  (:action deliver-vaccine

    :parameters
      (?v - vehicle
       ?p - vaccine-package
       ?l - location)

    :precondition
      (ready-for-delivery ?p ?v ?l)

    :effect
      (and
        (delivered ?p)
        (not (loaded ?p ?v))
        (not (protected ?p))
        (not (in-transit ?p))

        (increase (total-cost) 1)
      )
  )

)
