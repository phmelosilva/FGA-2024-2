function add(a, b) {
    return a + b;
  }
  
  module.exports = add;
  
  test('Some dois números', () => {
    expect(add(2, 3)).toBe(5);
    expect(add(-1, 1)).toBe(0);
    expect(add(0, 0)).toBe(0);
  });
