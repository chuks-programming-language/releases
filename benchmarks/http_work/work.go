package main

import ("fmt"; "net/http")

func main() {
    http.HandleFunc("/", func(w http.ResponseWriter, r *http.Request) {
        sum := 0
        for i := 0; i < 10000; i++ { sum += (i * i) % 7 }
        fmt.Fprintf(w, "{\"result\":%d}", sum)
    })
    http.ListenAndServe(":9090", nil)
}
