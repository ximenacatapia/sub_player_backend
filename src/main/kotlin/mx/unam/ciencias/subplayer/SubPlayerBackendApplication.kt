package mx.unam.ciencias.subplayer

import org.springframework.boot.autoconfigure.SpringBootApplication
import org.springframework.boot.runApplication

@SpringBootApplication
class SubPlayerBackendApplication

fun main(args: Array<String>) {
	runApplication<SubPlayerBackendApplication>(*args)
}
