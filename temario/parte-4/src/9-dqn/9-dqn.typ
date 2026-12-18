#import "@preview/typslides:1.4.0": *

#show: typslides.with(
  ratio: "16-9",
  theme: "greeny",
)

#set text(lang: "es")
#set text(hyphenate: false)

#set figure(numbering: none)
#set document(date: none)

#let colmath(x, color: red) = text(fill: color)[$#x$]

#let tgt = rgb("4E8A12") // TD-target
#let err = rgb("D95B30") // TD-error

// *****************************************************************************

#front-slide(
  title: "Aprendizaje por refuerzo profundo",
  subtitle: [_Deep Q-Networks_ (DQN)],
  authors: "Antonio Manjavacas",
)

// *****************************************************************************

#table-of-contents(title: "Contenidos")

// *****************************************************************************

#slide(title: [Recapitulando...])[

  #framed[Los métodos de RL #stress[basados en valor] (_value-based_) aproximan la función de valor para obtener la política óptima.]

  1. *Estiman la función de valor* $V(s)$ o $Q(s,a)$, ya sea mediante la propia experiencia o demostraciones.

    - Normalmente, $Q(s,a)$ porque no se requiere un modelo del entorno.

  2. *Derivan una política* óptima ($Q approx Q_*$) a partir de esta estimación:

  $ pi(s) = op("argmax")_a Q(s,a) $

]

// ***********************

#slide(title: [Recapitulando...])[

  #image("images/metodos_valor_q.png")

]

// *****************************************************************************

#slide(title: [Recapitulando...])[

  #framed[Los métodos #stress[_off-policy_] emplean dos políticas diferentes.]

  - La *política de comportamiento* $mu$, que genera experiencia y tiende a ser estocástica ($epsilon$-_greedy_) para poder explorar.

  - La *política objetivo* $pi$, determinista y voraz (_greedy_) con respecto a la función de valor aprendida.

]

// *****************************************************************************

#slide(title: [Recapitulando...])[

  #framed[El algoritmo #stress[Q-learning] es _off-policy_ y basado en valor.]

  Realiza la estimación de valores $Q$ de la siguiente forma:

  #grayed[$
      Q(S_t, A_t) <- Q(S_t, A_t) + alpha[R_(t+1) + gamma #h(0.1cm) op("max")_a Q(S_(t+1), a) - Q(S_t, A_t)]
    $]

  - La política de comportamiento es $epsilon$-_greedy_.
  - La política objetivo es _greedy_ ($op(max)_a$).
]

// *****************************************************************************

#slide(title: [Recapitulando...])[

  // Mismos colores que en images/td_target.png
  #let tgt = rgb("4E8A12")
  #let err = rgb("D95B30")

  #grayed[$
      Q(S_t, A_t) <- Q(S_t, A_t) + alpha [colmath(overbrace(colmath(underbrace(R_(t+1) + gamma #h(0.1cm) display(op("max")_a) Q(S_(t+1), a), "TD-target"), color: tgt) - Q(S_t, A_t), "TD-error" #h(0.1cm) delta_t), color: err)]
    $]

  - #text(fill: tgt)[*TD-_target_*]: *valor objetivo* hacia el que movemos $Q(S_t, A_t)$. Combina la recompensa observada con el valor estimado del siguiente estado.

    - Emplea _bootstrapping_ (estima a partir de otra estimación): baja varianza, pero sesgado.

  - #text(fill: err)[*TD-_error_* $delta_t$]: diferencia entre el TD-_target_ y la estimación actual. Indica *cuánto* y *en qué dirección* corregir $Q(S_t, A_t)$; $alpha$ fija qué fracción se corrige.

]

// *****************************************************************************

#slide(title: [Recapitulando...])[

  #v(1cm)

  #image("images/td_target.png")

]

// *****************************************************************************

#slide(title: [Recapitulando...])[

  #cols[

  #emoji.warning *Limitaciones* de los métodos tabulares:

  - Escalabilidad.
  - Problemas continuos.
  - Generalización.

  #emoji.checkmark.box *Alternativa*: aproximación de la función de valor. Dado un vector de pesos $bold(w)$:

  $ hat(Q)_bold(w)(s,a) tilde.eq Q_*(s,a) $

  ][

    #image("images/tabular-approx.png")

  ]


]

// *****************************************************************************

#slide(title: [Recapitulando...])[

  La *regla de actualización de pesos* para #stress[_Q-learning_] empleando una función acción-valor aproximada $hat(Q)_bold(w)$ es:


  #grayed[$
    bold(w) <- bold(w) + alpha [colmath(overbrace(colmath(underbrace(R_(t+1) + gamma #h(0.1cm) display(max_a) hat(Q)_bold(w)(S_(t+1), a), "TD-target"), color: tgt) - hat(Q)_bold(w)(S_t, A_t), "TD-error" #h(0.1cm) delta_t), color: err)] gradient_bold(w) hat(Q)_bold(w)(S_t, A_t)
  $]

  - Es un método *semi-gradiente*: el _TD-target_ depende de $bold(w)$, pero se trata como constante al derivar.

  #emoji.warning Al actualizar $bold(w)$, el _target_ también cambia (el *objetivo* se mueve).

  Veremos cómo solucionarlo...
  
]

// *****************************************************************************

#slide(title: [Recapitulando...])[

  #image("images/actualizacion_w.png")

]

// *****************************************************************************

#title-slide[Redes _Q_]

// *****************************************************************************

#slide(title:[Redes _Q_])[

  #cols[
    #framed[Las #stress[redes neuronales] permiten aproximar la función de valor.]

    La red neuronal que aproxima $Q(s,a)$ se denomina *red Q* o #stress[_Q-network_].
    
    #v(.5cm)

    _¿Qué arquitectura es más adecuada?_

  ][
    #image("images/nns.png")
  ]

]

// *****************************************************************************

#slide(title:[Redes _Q_])[

  #cols[
    
    #framed(title:"Una salida por acción")[Una sola pasada por la red da los valores de todas las acciones, y el _max_ solamente supone comparar entre $|cal(A)|$ valores.]

  ][
    #image("images/nn_salida_por_accion.png")

    #emoji.checkmark.box DQN emplea esta arquitectura.
  ]

]

// *****************************************************************************

#slide(title:[Redes _Q_])[

  #cols[
    
    #framed(title:"Acciones discretas como entrada")[Para *espacios de acciones discretos*, hacen falta $|cal(A)|$ pasadas, una por acción.]

  ][
    #image("images/nn_accion_entrada.png")
  ]

  #emoji.crossmark Funciona, pero no es escalable con espacios de acciones grandes.

]

// *****************************************************************************

#slide(title:[Redes _Q_])[

  #cols[
    
    #framed(title:"Acciones continuas como entrada")[En *espacios de acciones continuos*, las acciones candidatas son infinitas.]

    - Es necesario resolver un problema de optimización por cada paso del aprendizaje. Puede haber varios óptimos locales.

  ][
    #image("images/nn_accion_entrada.png")

    #emoji.warning El algoritmo *DDPG* nos dará la solución a estos problemas.

  ]

]

// *****************************************************************************

#slide(title:[Redes _Q_])[

  #cols[
    
    #stress[DQN] emplea una salida por acción.
    
    - Solamente permite trabajar con espacios de *acciones discretos*.

  ][
    #image("images/nn_salida_por_accion.png")
  ]

]

// *****************************************************************************

#slide(title:[Problemas de las redes _Q_])[

  #framed[1. *El objetivo no es estacionario*.]

  #emoji.crossmark El TD-_target_ *depende de los mismos pesos* $bold(w)$ que estamos actualizando.

  - Siguiendo la analogía del aprendizaje supervisado, "las etiquetas no son fijas".

  #emoji.crossmark ¡La *generalización* lo empeora!

  - Estados adyacentes temporalmente, $S_t$ y $S_(t+1)$, suelen ser parecidos.
  - Al subir $hat(Q)_bold(w) (S_t, A_t)$, también lo hace $hat(Q)_bold(w) (S_(t+1), dot)$, y con él el _target_.

]

// *****************************************************************************

#slide(title:[Problemas de las redes _Q_])[

  #image("images/objetivo_movil.png")

]

// *****************************************************************************

#slide(title:[Problemas de las redes _Q_])[

  #framed[2. *Muestras correlacionadas*.]

  #emoji.crossmark *Las transiciones consecutivas* de un episodio se parecen mucho entre sí.

  - Esto es un problema en la aplicación de SGD: la red se ajusta en exceso a la zona del espacio que está visitando en ese momento, y olvida el resto (_catastrophic forgetting_).

  #emoji.crossmark La *distribución de estados* cambia a medida que cambia la política.

]

// *****************************************************************************

#slide(title:[Problemas de las redes _Q_])[

  #image("images/muestras_correlacionadas.png")

]

// *****************************************************************************

#slide(title:[Problemas de las redes _Q_])[

  #framed[3. *La "tríada mortal"* (_deadly triad_, #emoji.books _Sutton & Barto, 11.3_).]

  El aprendizaje puede volverse *inestable* o *divergir* al combinar:

  1. *Aproximación de funciones*: los pesos $bold(w)$ se comparten, así que actualizar un estado modifica otros.
  2. *_Bootstrapping_*: el _target_ usa nuestras propias estimaciones $hat(Q)_bold(w)$.
  3. *_Off-policy_*: los datos los genera $mu$ ($epsilon$-_greedy_), pero aprendemos $pi$ (_greedy_).

  #emoji.checkmark.box Cualquier combinación de *dos* de ellos es estable.

  #emoji.crossmark _Q-learning_ con una red _Q_ reúne *los tres*.

]

// *****************************************************************************

#slide(title:[Problemas de las redes _Q_])[

  #image("images/triada_mortal.png")

]

// *****************************************************************************

#slide(title:[Ejemplo])[

  *Ejemplo* (#emoji.books _Sutton & Barto, 11.2_): *un único peso* $w$, $hat(Q)_w (s_1) = w$ y $hat(Q)_w (s_2) = 2w$.

  - Sólo se entrena la transición $s_1 -> s_2$, con $R = 0$ (el valor correcto es $w = 0$).

  #grayed[$
    w <- w + alpha [colmath(overbrace(colmath(underbrace(0 + gamma dot 2w, "TD-target"), color: tgt) - w, delta #h(0.1cm) = #h(0.1cm) (2 gamma - 1) w), color: err)] underbrace(1, gradient_w hat(Q)_w (s_1)) = (1 + alpha (2 gamma - 1)) w
  $]

  #emoji.crossmark Si $gamma > 0.5$, $w$ crece sin límite: ¡*diverge*!

  - Al subir $w$ para acercar $hat(Q)_w (s_1)$ al _target_, $hat(Q)_w (s_2)$ sube el doble... y con él, el _target_. Se persigue un objetivo que se aleja más rápido.

]

// *****************************************************************************

#slide(title:[Problemas de las redes _Q_])[

  #image("images/ejemplo_divergencia.png")

]

// *****************************************************************************

#slide(title:[Problemas de las redes _Q_])[

  En el ejemplo, basta con *quitar uno* de los tres elementos para evitar la divergencia:

  - *Sin aproximación* (tabular): $s_1$ y $s_2$ tienen valores independientes. Actualizar $s_1$ no mueve el _target_.

  - *Sin _bootstrapping_* (Monte Carlo): el _target_ es el retorno real, $G_t = 0$, que no depende de $w$. Por tanto, $w -> 0$.

  - *Sin _off-policy_*: también se entrenaría la transición de $s_2$ al estado terminal ($delta = 0 - 2w$), que empuja $w$ hacia 0 con más fuerza de la que lo hace crecer.

  #emoji.warning DQN *sigue combinando los tres*: no elimina la tríada mortal, pero la *mitiga* para que el entrenamiento sea estable en la práctica.

]

// *****************************************************************************

#title-slide[_El algoritmo DQN_]

// *****************************************************************************

#front-slide(
  title: "Aprendizaje por refuerzo profundo",
  subtitle: [_Deep Q-Networks_ (DQN)],
  authors: "Antonio Manjavacas",
)

// *****************************************************************************