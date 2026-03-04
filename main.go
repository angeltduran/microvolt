package main

import (
    "fmt"
    "io/ioutil"
    "path/filepath"
    "strconv"
    "strings"
    "time"
)

func readEnergyUJ(path string) (uint64, error) {
    b, err := ioutil.ReadFile(path)
    if err != nil {
        return 0, err
    }
    s := strings.TrimSpace(string(b))
    v, err := strconv.ParseUint(s, 10, 64)
    return v, err
}

func findEnergyFiles() ([]string, error) {
    dirs, err := filepath.Glob("/sys/class/powercap/intel-rapl:*")
    if err != nil {
        return nil, err
    }
    var out []string
    for _, d := range dirs {
        p := filepath.Join(d, "energy_uj")
        out = append(out, p)
    }
    return out, nil
}

func main() {
    files, err := findEnergyFiles()
    if err != nil {
        panic(err)
    }
    if len(files) == 0 {
        fmt.Println("no intel_rapl energy_uj files found")
        return
    }

    // sample twice
    e1 := uint64(0)
    for _, f := range files {
        v, _ := readEnergyUJ(f)
        e1 += v
    }
    t1 := time.Now()
    time.Sleep(1 * time.Second)
    e2 := uint64(0)
    for _, f := range files {
        v, _ := readEnergyUJ(f)
        e2 += v
    }
    t2 := time.Now()

    deltaUJ := float64(int64(e2) - int64(e1)) // microjoules
    seconds := t2.Sub(t1).Seconds()
    watts := (deltaUJ / 1e6) / seconds
    fmt.Printf("CPU power ~= %.3f W\n", watts)
}