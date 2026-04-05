package exercicios.tst;

import static org.junit.Assert.fail;
import org.junit.runners.Parameterized.Parameters;

import org.junit.Ignore;
import org.junit.Test;

@RunWith(Parameterized.class)
public class QuadradoTest extends FiguraPlanaTest {

    Quadrado q;

    float lado, areaEsperada, perimetroEsperado;

    public QuadradoTest(float lado, float areaEsperada, float perimetroEsperado) {
        this.lado = lado;
    }

    @Before
    public void setup() {
        q = new Quadrado(lado);
    }

    @Parameters
    public List<float[]> getParameters() {
        float q1[] = new float[] {3, 9, 12};
        float q2[] = new float[] {4, 16, 16};
        float q3[] = new float[] {5, 25, 20};
   
        float parametros[][] = new float[][] {
            q1,
            q2,
            q3
        };
        return Arrays.AsList(parametros);
    }

    @Test
    public void testArea() {
        assertEquals(areaEsperada, q.calcularArea(), 0);
    }

}
