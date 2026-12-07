# Reglas
- El numero indica el orden en que se deben de ejecutar los scripts.
- Si tienen el mismo numero es porque se pueden ejecutar en cualquier orden (del mismo numero) sin dar error
- Los archivos que empiezan del 1_ al 4_ Son scripts que se deben de ejecutar una vez. (No deben de contener comandos como "alter tables" o "update")
- Cada cambio a la tablas ya existentes se debe de guardar los comandos "alter o update" en el archivo "6_cambios_[fecha]" donde [fecha] es la fecha del dia en que hicieron esos cambios en formato el siguiente formato ddmmyyyy. Si no existe se crea el archivo

## Significa de cada numero al inicio del nombre

### Scripts que solo se deben de ejecutar una vez
1: Creacion de tablas 
scripts que se deben de ejecutar de primero, creacion de tablas y esquemas

2: Creacion de las vistas
scripts que se ejecutan unicmente para la creacion de tablas de tipo "vistas"

3: Insercion de datos prioritarios
Scripts que solo contiene data y dene de ser agregada a la bd para que el sistema funcione (da error en caso de no tenerla)

4: Insercion de datos secundarios
Scripts que solo contiene data que requiere el sistema en produccion pero no es necesaria para que el sistema funcione. (No da error por no tener esta data)

### Scripts que se pueden ejecutar mas de una vez
5: Insercion de datos de pruebas
Scripts con data que no debe de quedar en produccion y unicamente se usara para testear el sistema en desarrollo. El scripts debe de evitar reinserciones de data de prueba, solo insertar data nueva.

6: Cambios a una bd ya existente
Script que aplica los cambios a una bd ya existente. (Este archivo se omite la primera vez que se crea la data y se insertan los archivos sql con numeros del 1 al 4)