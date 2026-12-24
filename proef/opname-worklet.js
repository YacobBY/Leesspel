// SPDX-License-Identifier: GPL-3.0-or-later
// Geeft het geluid van de microfoon door aan de pagina, in stukjes van een tiende seconde.
class Opname extends AudioWorkletProcessor {
  constructor() {
    super();
    this.buf = new Float32Array(1600);
    this.n = 0;
  }
  process(inputs) {
    const kanaal = inputs[0] && inputs[0][0];
    if (!kanaal) return true;
    for (let i = 0; i < kanaal.length; i++) {
      this.buf[this.n++] = kanaal[i];
      if (this.n === this.buf.length) { this.port.postMessage(this.buf.slice(0)); this.n = 0; }
    }
    return true;
  }
}
registerProcessor('opname', Opname);
