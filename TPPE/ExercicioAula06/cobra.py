from typing import List

def find_snake_on_grid(grid: List[str]) -> List[List[int]]:
    # Inicializando a Lista de Coordenadas e os valores de cada posição como 0
    coordenadas = []
    snake_x = 0
    snake_y = 0
    
    # Loop para passar pelo grid até encontrarmos a cabeça e salvar suas coordenadas
    for i in range(len(grid)):
        for j in range(len(grid[i])):
            # Procurando e obtendo as coordenadas da cabeça
            if grid[i][j] == 'h':
                # Salvando as coordenadas, de acordo com o formato que o exercício solicita
                coordenadas.append([j, i])
                snake_x = i
                snake_y = j
                break
        
        # Assim que achar a cabeça, não precisamos pecorrer mais a lista correspondente ao grid
        if len(coordenadas) == 1:
            break

    # Pegando altura e largura do grid para lidar com as bordas
    altura = len(grid) - 1
    largura = len(grid[-1]) - 1

    # Loop para buscar e achar cada coordenada do corpo da cobra, começando pelas coordenadas da cabeça
    while(True):
        # Verificando cada lado da coordenada
        for lado in range(5):
            #Verificando a esquerda
            if lado == 0:
                if snake_y - 1 >= 0: #Garantir que está dentro do Grid
                    if grid[snake_x][snake_y - 1] == '>':
                        coordenadas.append([snake_y - 1, snake_x])
                        break
            # Verificando a direita
            if lado == 1:
                if snake_y + 1 <= largura: #Garantir que está dentro do Grid
                    if grid[snake_x][snake_y + 1] == '<':
                        coordenadas.append([snake_y + 1, snake_x])
                        break      
            # Verificando lado superior
            if lado == 2:
                if snake_x - 1 >= 0: #Garantir que está dentro do Grid
                    if grid[snake_x - 1][snake_y] == 'v':
                        coordenadas.append([snake_y, snake_x - 1])
                        break   
            # Verificando lado inferior
            if lado == 3:
                if snake_x + 1 <= altura: #Garantir que está dentro do Grid
                    if grid[snake_x + 1][snake_y] == '^':
                        coordenadas.append([snake_y, snake_x + 1])
                        break   
            # Não há mais lados para serem verificados
            if lado == 4:
                break
        
        # Atualizando as coordenadas da verificação atual, com a última coordenada encontrada
        snake_x = coordenadas[-1][1]
        snake_y = coordenadas[-1][0]

        # Se não há mais lados para serem verificados, então percorremos toda a cobra
        if lado == 4:
            break

    # Monstrando cada uma das Coordenadas
    for coordenada in coordenadas:
        print(coordenada)

    return coordenadas

find_snake_on_grid(
    [
        "v<<",
        "vh<",
        ">>^",
    ]
)

print("____________________\n")

find_snake_on_grid(
    [
        " >>h   ",
        " ^   v ",
        " ^<<<< ",
    ]
)
