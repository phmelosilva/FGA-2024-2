def seven_segmentify(time_: str) -> str:
    representacoes = {
        ' ': ('   ', '   ', '   '),
        '0': (' _ ', '| |', '|_|'),
        '1': ('   ', '  |', '  |'),
        '2': (' _ ', ' _|', '|_ '),
        '3': (' _ ', ' _|', ' _|'),
        '4': ('   ', '|_|', '  |'),
        '5': (' _ ' , '|_ ', ' _|'),
        '6': (' _ ', '|_ ', '|_|'),
        '7': (' _ ', '  |', '  |'),
        '8': (' _ ', '|_|', '|_|'),
        '9': (' _ ', '|_|', ' _|'),
        ':': ('  ', ' .', ' .')
    }

    horas, minutos = time_.split(':')

    if horas[0] == '0':
        horas_digito = [representacoes[digito] for digito in horas]
        horas_digito[0] = representacoes[' ']
    else:
        horas_digito = [representacoes[digito] for digito in horas]
        
    minutos_digito = [representacoes[digito] for digito in minutos]
    dois_pontos = representacoes[':']

    linhas = []

    for i in range(3):
        linha = (
            horas_digito[0][i] + horas_digito[1][i] +
            dois_pontos[i] + ' ' +
            minutos_digito[0][i] + minutos_digito[1][i]
        )
        linhas.append(linha)

    return '\n'.join(linhas)

resultado = seven_segmentify("13:24")
print(resultado)