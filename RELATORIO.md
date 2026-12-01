**T3 — Decodificador UTF-8**
**Grupo 23**

**Link para o repositório público:** https://github.com/beilkematos/t3-tecprog

**Integrantes e contribuições**
Bruno Matos: Makefile, implementou a leitura dos nomes dos arquivos e a decodificação de caracteres UTF-8 de dois a quatro bytes.
Kayque Soares: Implementou a abertura e o fechamento dos arquivos e a cópia da entrada byte a byte. Organizou os casos de teste e o relatório.
Tales Borges: Implementou a conversão de valores para hexadecimal e a gravação de uma linha por caractere ASCII no arquivo de saída.

O programa lê um byte de cada vez. Para caracteres ASCII, o primeiro byte já contém o valor completo. Nas sequências maiores, a máscara do primeiro byte depende do comprimento. Cada continuação desloca o valor acumulado seis bits à esquerda e acrescenta os seis bits inferiores do byte lido.

**Dificuldades de implementação**

O retorno zero de uma leitura indica fim de arquivo. Já a leitura de um byte de valor zero retorna um e deve gerar a linha 0x0. Outra diferença importante aparece na saída: o LF faz parte da linha gravada, enquanto o NUL apenas indica à rotina de escrita onde parar. O conversor trata o valor zero separadamente ao procurar o primeiro dígito significativo.

**Testes da versão de referência**

Os três casos do enunciado foram comparados com as saídas esperadas. Todos coincidiram, inclusive as quebras de linha. O teste adicional usa o primeiro e o último valor de cada faixa de comprimento do UTF-8, de U+0000 até U+10FFFF. Por fim, uma entrada vazia foi processada com uma saída já preenchida, que ficou com zero bytes.
