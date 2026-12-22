
(define (problem vaccine-char-problem)

  (:domain vaccine-distribution)

  (:objects

    ; Locations
    warehouse
    char-a char-b char-c char-d char-e char-f - location

    ; Vehicle
    boat-1 - vehicle

    ; Vaccine packages
    vaccine-a vaccine-b vaccine-c
    vaccine-d vaccine-e vaccine-f - vaccine-package
  )

  (:init

    ; Initial action cost
    (= (total-cost) 0)

    ; Boat starts at warehouse and is broken
    (at boat-1 warehouse)
    (boat-broken boat-1)

    ; Repair facility at warehouse
    (repair-station warehouse)

    ; Cold-chain equipment
    (cold-box-equipped boat-1)

    ; Remote communities
    (remote-char char-a)
    (remote-char char-b)
    (remote-char char-c)
    (remote-char char-d)
    (remote-char char-e)
    (remote-char char-f)

    ; =================================
    ; RIVER CONNECTIONS AND THEIR COSTS
    ; =================================

    ; CHEAP ROUTES: cost 2

    (connected warehouse char-a)
    (connected char-a warehouse)
    (cheap-route warehouse char-a)
    (cheap-route char-a warehouse)

    (connected char-a char-c)
    (connected char-c char-a)
    (cheap-route char-a char-c)
    (cheap-route char-c char-a)

    (connected char-b char-e)
    (connected char-e char-b)
    (cheap-route char-b char-e)
    (cheap-route char-e char-b)

    (connected char-d char-f)
    (connected char-f char-d)
    (cheap-route char-d char-f)
    (cheap-route char-f char-d)


    ; MEDIUM ROUTES: cost 5

    (connected char-a char-d)
    (connected char-d char-a)
    (medium-route char-a char-d)
    (medium-route char-d char-a)

    (connected char-b char-c)
    (connected char-c char-b)
    (medium-route char-b char-c)
    (medium-route char-c char-b)

    (connected char-c char-d)
    (connected char-d char-c)
    (medium-route char-c char-d)
    (medium-route char-d char-c)

    (connected char-c char-f)
    (connected char-f char-c)
    (medium-route char-c char-f)
    (medium-route char-f char-c)


    ; EXPENSIVE ROUTES: cost 8

    (connected warehouse char-b)
    (connected char-b warehouse)
    (expensive-route warehouse char-b)
    (expensive-route char-b warehouse)

    (connected char-c char-e)
    (connected char-e char-c)
    (expensive-route char-c char-e)
    (expensive-route char-e char-c)

    (connected char-e char-f)
    (connected char-f char-e)
    (expensive-route char-e char-f)
    (expensive-route char-f char-e)


    ; =================================
    ; VACCINE PACKAGES AT WAREHOUSE
    ; =================================

    (package-at vaccine-a warehouse)
    (package-at vaccine-b warehouse)
    (package-at vaccine-c warehouse)
    (package-at vaccine-d warehouse)
    (package-at vaccine-e warehouse)
    (package-at vaccine-f warehouse)

    ; All packages are required
    (required vaccine-a)
    (required vaccine-b)
    (required vaccine-c)
    (required vaccine-d)
    (required vaccine-e)
    (required vaccine-f)

    ; Vaccine destinations
    (destination vaccine-a char-a)
    (destination vaccine-b char-b)
    (destination vaccine-c char-c)
    (destination vaccine-d char-d)
    (destination vaccine-e char-e)
    (destination vaccine-f char-f)

  )

  ; Goal: every required vaccine must be delivered
  (:goal

    (forall
      (?p - vaccine-package)

      (imply
        (required ?p)
        (delivered ?p)
      )
    )
  )

  ; Minimize total action cost
  (:metric minimize (total-cost))

)
