      *> EXEMPLO DIDATICO - NAO EXECUTAR SEM LIMITES!
      *> Demonstra o conceito, nao reproduz a arquitetura de uma IA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOOP-DEMO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-FIM PIC X VALUE 'N'.
       PROCEDURE DIVISION.
           DISPLAY 'bind:41515' WITH NO ADVANCING
           PERFORM UNTIL WS-FIM = 'S'
               DISPLAY ':0' WITH NO ADVANCING
           END-PERFORM
           GOBACK.
