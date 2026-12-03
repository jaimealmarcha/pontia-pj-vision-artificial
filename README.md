# 🍎 Proyecto Júpiter: Transformación de Datos y Visión Artificial — Pontia Logista

![Python](https://img.shields.io/badge/Python-3.10+-blue?logo=python&logoColor=white)
![SQL](https://img.shields.io/badge/SQL-Relational_Model-orange?logo=mysql&logoColor=white)
![Deep Learning](https://img.shields.io/badge/Deep_Learning-ViT_%7C_EfficientNet_%7C_MobileNetV2-red?logo=tensorflow&logoColor=white)
![Power BI](https://img.shields.io/badge/Power_BI-Dashboards-yellow?logo=powerbi&logoColor=black)
![GenAI](https://img.shields.io/badge/GenAI-LLMs_%26_RAG-purple)

Proyecto integral de ingeniería, análisis y ciencia de datos desarrollado para **Pontia Logista**, enfocado en optimizar la cadena de suministro y distribución de frutas. El objetivo principal es evolucionar desde un almacenamiento desestructurado en archivos JSON hacia una infraestructura relacional sólida, automatizar el etiquetado de mercancía mediante **Visión Artificial** y habilitar la consulta inteligente de indicadores mediante **IA Generativa**.

---

## 📋 Tabla de Contenidos
1. [Contexto y Objetivos](#-contexto-y-objetivos)
2. [Arquitectura y Modelo Relacional](#-arquitectura-y-modelo-relacional)
3. [EDA y Calidad del Dato](#-eda-y-calidad-del-dato)
4. [Automatización y Modelos Predictivos (ML vs. DL)](#-automatización-y-modelos-predictivos-ml-vs-dl)
5. [Métricas, KPIs y Dashboards (Power BI)](#-métricas-kpis-y-dashboards-power-bi)
6. [Propuesta de IA Generativa](#-propuesta-de-ia-generativa)
7. [Conclusiones y Trabajo Futuro](#-conclusiones-y-trabajo-futuro)
8. [Equipo](#-equipo)

---

## 🎯 Contexto y Objetivos

Pontia Logista necesitaba estructurar sus registros operativos de distribución de fruta (15 variedades) para tomar decisiones basadas en datos y reducir los costes derivados del etiquetado manual. El proyecto se dividió en **4 ejes fundamentales**:

1. **Ingeniería de Datos:** Normalización de archivos JSON originales en un modelo relacional optimizado.
2. **Calidad del Dato (EDA):** Detección y tratamiento de anomalías, duplicados e inconsistencias frente a reglas de negocio.
3. **Automatización del Etiquetado:** Comparativa entre modelos tabulares (Machine Learning) y clasificación de imágenes (Deep Learning) para identificar tipos de fruta.
4. **Business Intelligence & GenAI:** Cálculo de 14 KPIs de negocio, visualización en Power BI y diseño de un asistente conversacional para consulta de métricas e incidencias.

---

## 🗄️ Arquitectura y Modelo Relacional

Los datos de partida consistían en múltiples archivos JSON (`Info_lote`, `Lotes`, `Proveedores`, `Proveedores-clientes`, `Tipo`, `Venta_en_cliente`) sin claves primarias ni integridad referencial.

* **Solución implementada:** Diseño de un esquema en estrella/copo de nieve centrado en la tabla transaccional **`producto`** y **`venta`**, conectadas a las dimensiones **`tipo`**, **`subtipo`**, **`marca`**, **`proveedor`**, **`lote`** y **`cliente`**.
* **Optimización:** Creación de Primary Keys numéricas (`TINYINT`, `SMALLINT`, `MEDIUMINT`) para minimizar el peso de la base de datos y acelerar las consultas analíticas.

---

## 🔍 EDA y Calidad del Dato

Sobre un volumen inicial de **70.549 registros**, se llevó a cabo una auditoría exhaustiva cruzando los datos con las reglas de negocio del cliente:

* **Valores Nulos y Negativos:**
  * Se eliminaron **113 registros** con pesos negativos (errores de pesaje/tara, `min: -101g`).
  * Se depuraron **2.011 registros** sin `coste_inicial` (2,85%).
  * Se conservaron los registros sin `precio_venta` (0,98%) o `tiempo_venta` (0,32%) para identificar **mermas y productos dañados** no entregados al cliente.
* **Validación de Reglas de Negocio:**
  * *Trazabilidad de Lotes:* Se detectaron y eliminaron **710 lotes conflictivos** (1.685 productos) que mezclaban distintas marcas o tipos de fruta.
  * *Tiempos logísticos:* Se limpiaron **907 registros** (1,29%) donde la fecha de venta era anterior a la de recogida.
  * *Consistencia de Marcas:* Se demostró que las 35 marcas operan con los 15 tipos de fruta, invalidando una regla teórica del cliente que habría supuesto descartar el 100% de la base de datos.
* **Resultado final:** Dataset limpio y consistente con **66.075 productos** validados.

---

## 🤖 Automatización y Modelos Predictivos (ML vs. DL)

Para automatizar la clasificación de las **15 categorías de fruta**, se evaluaron dos enfoques:

### 1. Enfoque Tabular (Machine Learning) ❌
* **Algoritmos probados:** Regresión Logística, Random Forest (GridSearchCV) y Gradient Boosting.
* **Variables:** Peso, coste inicial, precio de venta, proveedor, cliente y variables derivadas (`€/kg`, hora y día de recogida).
* **Resultado:** **F1-Macro < 0.05** (Accuracy ~28%, sesgado hacia la clase mayoritaria *Guava*).
* **Conclusión:** Las variables transaccionales y de precios son demasiado homogéneas entre frutas (precio medio en torno a `3,48€ - 3,51€/kg`), haciendo inviable la clasificación sin información visual.

### 2. Enfoque Visión Artificial (Deep Learning) ✅
Tras eliminar imágenes duplicadas mediante análisis de hash/píxeles y aplicar técnicas de *Data Augmentation* (rotaciones, zoom, brillo), se entrenaron tres arquitecturas mediante *Transfer Learning*:

| Arquitectura | Enfoque / Detalles | Métrica en Test |
| :--- | :--- | :--- |
| **Vision Transformer (ViT)** | Split 80/20 + Data Augmentation | **99.97% Accuracy / F1** |
| **EfficientNetB0** | 2 fases (Feature Extraction + Fine-Tuning últimas 30 capas) | **0.9925 F1-Macro** |
| **MobileNetV2** | Modelo ligero adaptado a 15 clases (2.023 img test) | **99.01% Accuracy** |

> 💡 Los modelos de visión artificial demostraron alta capacidad de generalización incluso al evaluarse con fotografías externas al dataset original.

---

## 📊 Métricas, KPIs y Dashboards (Power BI)

Se definieron y calcularon **14 KPIs clave** (ajustando precios en `€/kg` y pesos en gramos) consolidados en un informe interactivo de **4 páginas en Power BI**:

1. **Resumen Ejecutivo:** Facturación total (**244.416,12 €** en septiembre), media diaria (**7.950,76 €**), margen de beneficio bruto constante (**41,15% – 42,25%**) y evolución temporal.
2. **Análisis de Clientes:** Matriz Cliente-Producto y comparativa Top 5 vs. Bottom 5 clientes (liderado por *SuperEconómico* con `2.254,74 €` y alta homogeneidad entre los principales compradores).
3. **Análisis de Proveedores y Marcas:** Rendimiento económico por proveedor y rentabilidad por fruta (*Guava* lidera ingresos con `20.510,64 €`, seguida de *Apple* con `11.641,33 €`).
4. **Operativa y Mermas:**
   * Picos logísticos: **13:00h** es la hora de mayor actividad (**2.905 recogidas**).
   * Control de pérdidas: **274,29 kg de fruta dañada** en el periodo, destacando *Guava* (263 uds) y *Apple* (151 uds) como las más vulnerables.

---

## 🧠 Propuesta de IA Generativa

Diseño conceptual de un sistema basado en **LLMs con arquitectura RAG / Tool Calling** para democratizar el acceso al dato sin riesgo de alucinaciones matemáticas:

* **Asistente de Auditoría e Incidencias:** Explica anomalías detectadas en el EDA y sugiere validaciones con negocio antes de alterar reglas.
* **Consulta de KPIs en Lenguaje Natural:** El usuario pregunta en lenguaje natural; el sistema invoca consultas SQL/Python autorizadas de solo lectura y el LLM redacta la interpretación citando las fuentes.

---

## 🚀 Conclusiones y Trabajo Futuro

* **Validación en Planta:** Probar los modelos ViT / EfficientNetB0 con cámaras reales en las instalaciones de Pontia Logista bajo distintas condiciones de iluminación y madurez de la fruta.
* **Gestión de Mermas:** Implementar una tabla específica de incidencias que diferencie mermas, devoluciones y extravíos sin perder trazabilidad.
* **Gobernanza y MLOps:** Automatizar los pipelines ETL de ingesta, controles de calidad y actualización programada de Power BI.

---

## 👥 Equipo

Proyecto desarrollado de forma colaborativa bajo una metodología de experimentación paralela (contrastando distintas arquitecturas y enfoques para seleccionar la solución óptima)
