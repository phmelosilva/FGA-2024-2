package junit_calculadora;

import static org.junit.Assert.assertEquals;
import org.junit.Test;
import calculadora.Calculadora;

public class CalculadoraTest {

  @Test
  public void testSoma() {
    Calculadora calculadora = new Calculadora();
    int sum = calculadora.soma(3,7);
    assertEquals(10, sum);
  }

  @Test
  public void testMultiplica() {
    Calculadora calculadora = new Calculadora();
    int mult = calculadora.multiplica(3,7);
    assertEquals(21, mult);
  }
}