//HELLOJOB JOB 1,NOTIFY=&SYSUID
//* Compile and link HELLO from the submitting user's CBL library.
//COBRUN   EXEC IGYWCL
//COBOL.SYSIN DD DSN=&SYSUID..CBL(HELLO),DISP=SHR
//LKED.SYSLMOD DD DSN=&SYSUID..LOAD(HELLO),DISP=SHR
//* Run only if compilation and linking completed successfully.
//         IF (RC = 0) THEN
//RUN      EXEC PGM=HELLO
//STEPLIB  DD DSN=&SYSUID..LOAD,DISP=SHR
//SYSOUT   DD SYSOUT=*
//         ENDIF
