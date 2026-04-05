package tst;

import static org.junit.Assert.assertEquals;

import java.util.Arrays;
import java.util.Collection;

import org.junit.Before;
import org.junit.Test;
import org.junit.runner.RunWith;
import org.junit.runners.Parameterized;
import org.junit.runners.Parameterized.Parameters;

import app.Triangulo;

@RunWith(Parameterized.class)
public class TrianguloTest extends FiguraPlanaTest{

    Triangulo triangulo;

    float lado, areaEsperada, perimetroEsperado;

    public TrianguloTest(float lado, float areaEsperada, float perimetroEsperado) {
        this.lado = lado;
        this.areaEsperada = areaEsperada;
        this.perimetroEsperado = perimetroEsperado;
    } 

    @Before
    public void setup() {
        triangulo = new Triangulo(lado);
    }

    @Parameters
    public static Collection<Object[]> getParameters() {
        Object[][] parametros = new Object[][] {
            {5, 4, 3},
            {3, 6, 5}
        };

        return Arrays.asList(parametros);
    }

    @Test
    public void testArea() {
        assertEquals(areaEsperada, triangulo.calcularArea(), 0);
    }

}
