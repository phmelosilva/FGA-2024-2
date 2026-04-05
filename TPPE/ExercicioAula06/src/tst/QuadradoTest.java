package tst;

import static org.junit.Assert.assertEquals;
import app.Quadrado;

import java.util.Arrays;
import java.util.Collection;

import org.junit.Before;
import org.junit.runners.Parameterized;
import org.junit.runners.Parameterized.Parameters;


import org.junit.Test;
import org.junit.runner.RunWith;

@RunWith(Parameterized.class)
public class QuadradoTest extends FiguraPlanaTest {

    Quadrado q;

    float lado, areaEsperada, perimetroEsperado;

    public QuadradoTest(float lado, float areaEsperada, float perimetroEsperado) {
        this.lado = lado;
        this.areaEsperada = areaEsperada;
        this.perimetroEsperado = perimetroEsperado;
    }

    @Before
    public void setup() {
        q = new Quadrado(lado);
    }

    @Parameters
    public static Collection<Object[]> getParameters() {
        Object[][] parametros = new Object[][] {
            {3f, 9f, 12f},
            {4f, 16f, 16f},
            {5f, 25f, 20f}
        };
        return Arrays.asList(parametros);
    }

    @Test
    public void testArea() {
        assertEquals(areaEsperada, q.calcularArea(), 0);
    }

    @Test
    public void testPerimetro() {
        assertEquals(perimetroEsperado, q.calcularPerimetro(), 0);
    }

}
