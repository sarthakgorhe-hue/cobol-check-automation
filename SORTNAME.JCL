//SORTNAME JOB 1,NOTIFY=&SYSUID
//* Input is FB, LRECL=80, with one name starting in column 1.
//* Use consistent case for alphabetical order in EBCDIC.
//* Choose a new name if the sequential OUTPUT.SORTOUT exists.
//SORTSTEP EXEC PGM=SORT
//SYSOUT   DD SYSOUT=*
//SORTIN   DD DSN=&SYSUID..INPUT(SORTIN),DISP=SHR
//SORTOUT  DD DSN=&SYSUID..OUTPUT.SORTOUT,
//            DISP=(NEW,CATLG,DELETE),
//            UNIT=SYSDA,SPACE=(TRK,(5,5),RLSE),
//            DCB=(RECFM=FB,LRECL=80,BLKSIZE=0)
//SYSIN    DD *
  SORT FIELDS=(1,80,CH,A)
/*
