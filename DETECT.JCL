//DETECT   JOB 1,NOTIFY=&SYSUID
//* Name Detective - submit this file directly from your workstation.
//* IGYWCLG compiles, links temporarily, then runs the program.
//* Read the report in GO.SYSOUT. The input stays unchanged.
//CHECK    EXEC IGYWCLG
//COBOL.SYSIN DD *
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DETECT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT NAME-FILE ASSIGN TO NAMELIST
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS IO-STATUS.
       DATA DIVISION.
       FILE SECTION.
       FD  NAME-FILE RECORDING MODE IS F.
       01  PERSON-NAME PIC X(80).
       WORKING-STORAGE SECTION.
       01  IO-STATUS PIC XX.
       01  LAST-NAME-READ PIC X(80) VALUE SPACES.
       01  TOP-NAME PIC X(80) VALUE SPACES.
       01  NAME-COUNT PIC 9(9) VALUE ZERO.
       01  TOP-COUNT PIC 9(9) VALUE ZERO.
       01  TIE-COUNT PIC 9(9) VALUE ZERO.
       01  TOTAL-NAMES PIC 9(9) VALUE ZERO.
       01  DISTINCT-NAMES PIC 9(9) VALUE ZERO.
       01  BLANK-ROWS PIC 9(9) VALUE ZERO.
       01  NUM-OUT PIC ZZZZZZZZ9.
       PROCEDURE DIVISION.
           OPEN INPUT NAME-FILE
           IF IO-STATUS NOT = '00' GO TO IO-FAILURE END-IF
           DISPLAY '              NAME DETECTIVE'
           DISPLAY '    COUNT  STATUS   NAME'
           DISPLAY '-------------------------------------------'
           PERFORM UNTIL IO-STATUS = '10'
               READ NAME-FILE
               EVALUATE IO-STATUS
                   WHEN '00' PERFORM CHECK-NAME
                   WHEN '10' CONTINUE
                   WHEN OTHER GO TO IO-FAILURE
               END-EVALUATE
           END-PERFORM
           CLOSE NAME-FILE
           IF IO-STATUS NOT = '00' GO TO IO-FAILURE END-IF
           IF NAME-COUNT > ZERO PERFORM PRINT-GROUP END-IF
           DISPLAY '-------------------------------------------'
           MOVE TOTAL-NAMES TO NUM-OUT
           DISPLAY NUM-OUT '  nonblank entries'
           MOVE DISTINCT-NAMES TO NUM-OUT
           DISPLAY NUM-OUT '  distinct names'
           COMPUTE NUM-OUT = TOTAL-NAMES - DISTINCT-NAMES
           DISPLAY NUM-OUT '  extra copies'
           MOVE BLANK-ROWS TO NUM-OUT
           DISPLAY NUM-OUT '  blank rows skipped'
           EVALUATE TRUE
               WHEN TOP-COUNT = 0
                   DISPLAY 'No names found.'
               WHEN TOP-COUNT = 1
                   DISPLAY 'All names are unique.'
               WHEN OTHER
                   MOVE TOP-COUNT TO NUM-OUT
                   DISPLAY 'Most frequent: ' FUNCTION TRIM(TOP-NAME)
                       ' (' FUNCTION TRIM(NUM-OUT) ' entries)'
                   IF TIE-COUNT > 1
                       MOVE TIE-COUNT TO NUM-OUT
                       DISPLAY FUNCTION TRIM(NUM-OUT)
                           ' names tied for first. First shown.'
                   END-IF
           END-EVALUATE
           MOVE 0 TO RETURN-CODE
           GOBACK.
       CHECK-NAME.
           IF PERSON-NAME = SPACES
               ADD 1 TO BLANK-ROWS
               EXIT PARAGRAPH
           END-IF
           IF NAME-COUNT > ZERO AND PERSON-NAME < LAST-NAME-READ
               DISPLAY 'Unsorted input. Run SORTNAME first.'
               CLOSE NAME-FILE
               MOVE 8 TO RETURN-CODE
               GOBACK
           END-IF
           IF PERSON-NAME NOT = LAST-NAME-READ
               IF NAME-COUNT > ZERO PERFORM PRINT-GROUP END-IF
               MOVE PERSON-NAME TO LAST-NAME-READ
               MOVE ZERO TO NAME-COUNT
           END-IF
           ADD 1 TO NAME-COUNT TOTAL-NAMES.
       PRINT-GROUP.
           ADD 1 TO DISTINCT-NAMES
           MOVE NAME-COUNT TO NUM-OUT
           IF NAME-COUNT > 1
               DISPLAY NUM-OUT '  REPEAT   ' LAST-NAME-READ
           ELSE
               DISPLAY NUM-OUT '  SINGLE   ' LAST-NAME-READ
           END-IF
           EVALUATE TRUE
               WHEN NAME-COUNT > TOP-COUNT
                   MOVE NAME-COUNT TO TOP-COUNT
                   MOVE LAST-NAME-READ TO TOP-NAME
                   MOVE 1 TO TIE-COUNT
               WHEN NAME-COUNT = TOP-COUNT
                   ADD 1 TO TIE-COUNT
           END-EVALUATE.
       IO-FAILURE.
           DISPLAY 'NAMELIST file status: ' IO-STATUS
           MOVE 12 TO RETURN-CODE
           GOBACK.
/*
//GO.NAMELIST DD DSN=&SYSUID..OUTPUT.SORTOUT,DISP=SHR
//GO.SYSOUT DD SYSOUT=*
