import { application } from "controllers/application"
import CountdownController from "controllers/countdown_controller"
import AutosaveAnswerController from "controllers/autosave_answer_controller"

application.register("countdown", CountdownController)
application.register("autosave-answer", AutosaveAnswerController)
