
package main

import (
	"net/http"

	"github.com/gin-gonic/gin"
)

func main() {
	// Crea una instancia de Gin con los middlewares de Logger y Recovery por defecto
	r := gin.Default()

	// Definir ruta GET básica
	r.GET("/ping", func(c *gin.Context) {
		c.JSON(http.StatusOK, gin.H{
			"message": "pong",
		})
	})

	// Iniciar servidor en el puerto 8080 (por defecto si no se especifica otro)
	r.Run(":5555")
}
