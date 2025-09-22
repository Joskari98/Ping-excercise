*** Settings ***
Library    String
Library    Collections
Library    OperatingSystem

*** Test Cases ***
Lue tiedostosta pingattavat osoitteet    
    ${addresses}=    Get File    C:\\Robot Framework\\webpages.txt
    ${addresses}=    Split To Lines    ${addresses}
    Set Global Variable    ${addresses}

Selvitä silmukassa ip ja keskiarvo seka luo vastaustiedosto
    ${path}=    Set Variable    C:\\Robot Framework\\
    Create File    ${path}pingvastaustiedosto.txt

    # Selvitetään kuinka monta osoitetta listassa on ja tallennetaan se muuttujaan ${count}
    ${count}=    Get Length    ${addresses}
    
    # Silmukka, joka käy listan läpi ja suorittaa pingin
    FOR    ${index}    IN RANGE    ${count}
        ${target}=    Get From List    ${addresses}    ${index}
        ${rc}    ${output}=    Run And Return Rc And Output    ping -4 -n 1 ${target}
        Log    ${output}
    

        # Etsitään tarvittavat tiedot outputista
        ${ip}=    Fetch From Right    ${output}    [
        ${ip}=    Fetch From Left    ${ip}    ]

        # Haetaan pingin keskimääräinen aika
        ${ping_average}=    Fetch From Right    ${output}    Average =
        ${ping_average}=    Strip String    ${ping_average}
        ${average_ms}=    Fetch From Left    ${ping_average}    ms
        ${average_ms}=    Convert To Integer    ${average_ms}

        # Testataan onko ping < 50ms
        Should Be True    ${average_ms} < 50

        # Tallennetaan tulokset
        Append To File    ${path}pingvastaustiedosto.txt    ${ip} ${average_ms}ms\n
    END


