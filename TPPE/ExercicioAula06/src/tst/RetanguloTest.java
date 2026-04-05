package tst;

import static org.junit.Assert.*;

import java.util.Arrays;
import java.util.Collection;

import org.junit.Before;
import org.junit.Test;
import org.junit.runner.RunWith;
import org.junit.runners.Parameterized;
import org.junit.runners.Parameterized.Parameters;

import app.Retangulo;

@RunWith(Parameterized.class)
public class RetanguloTest extends FiguraPlanaTest {

    Retangulo r;
    float lado1, lado2, areaEsperada, perimetroEsperado;

    public RetanguloTest(float lado1, float lado2, float areaEsperada, float perimetroEsperado) {
        this.lado1 = lado1;
        this.lado2 = lado2;
        this.areaEsperada = areaEsperada;
        this.perimetroEsperado = perimetroEsperado;
    }

    @Before
    public void setup() {
        r = new Retangulo(lado1, lado2);
    }

    @Parameters
    public static Collection<Object[]> getParameters() {
        Object[][] parametros = new Object[][] {
            {3f, 5f, 15f, 16f},
            {5f, 4f, 20f, 18f},
            {10f, 20f, 200f, 60f}
        };
        
        return Arrays.asList(parametros);
    }

    @Test
    public void testArea() {
        assertEquals(areaEsperada, r.calcularArea(), 0);
    }
    
	@Test
    public void testPerimetro() {
        assertEquals(perimetroEsperado, r.calcularPerimetro(), 0);
    }

}
