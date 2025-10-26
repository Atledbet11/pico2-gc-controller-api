package controllerapi

import (
    "bufio"
    "bytes"
    "encoding/binary"
    "encoding/json"
    "fmt"
    "io"
    "time"

    serial "go.bug.st/serial"
)

type Client struct {
    port serial.Port
    r    *bufio.Reader
    w    io.Writer
}

type Options struct {
    PortName string
    Baud     int // ignored for USB CDC but required by API; 115200 is fine
    Timeout  time.Duration
}

func Open(opts Options) (*Client, error) {
    mode := &serial.Mode{BaudRate: 115200}
    if opts.Baud > 0 {
        mode.BaudRate = opts.Baud
    }
    p, err := serial.Open(opts.PortName, mode)
    if err != nil {
        return nil, fmt.Errorf("open serial: %w", err)
    }
    if opts.Timeout > 0 {
        _ = p.SetReadTimeout(opts.Timeout)
    } else {
        _ = p.SetReadTimeout(2 * time.Second)
    }
    return &Client{port: p, r: bufio.NewReader(p), w: p}, nil
}

func (c *Client) Close() error {
    if c.port != nil {
        return c.port.Close()
    }
    return nil
}

// send any JSON-serializable value using 4-byte BE length prefix
func (c *Client) send(v any) error {
    payload, err := json.Marshal(v)
    if err != nil {
        return err
    }
    var hdr [4]byte
    binary.BigEndian.PutUint32(hdr[:], uint32(len(payload)))
    if _, err := c.w.Write(hdr[:]); err != nil {
        return err
    }
    _, err = c.w.Write(payload)
    return err
}

// recv into a map[string]any (or use json.RawMessage if you prefer)
func (c *Client) recv() (map[string]any, error) {
    var hdr [4]byte
    if _, err := io.ReadFull(c.r, hdr[:]); err != nil {
        return nil, err
    }
    n := binary.BigEndian.Uint32(hdr[:])
    if n > 1<<20 {
        return nil, fmt.Errorf("payload too large: %d", n)
    }
    buf := make([]byte, n)
    if _, err := io.ReadFull(c.r, buf); err != nil {
        return nil, err
    }
    dec := json.NewDecoder(bytes.NewReader(buf))
    dec.UseNumber()
    var out map[string]any
    if err := dec.Decode(&out); err != nil {
        return nil, err
    }
    return out, nil
}

func (c *Client) Ping() (map[string]any, error) {
    if err := c.send(map[string]any{"type": "ping"}); err != nil {
        return nil, err
    }
    return c.recv()
}

func (c *Client) GetStatus() (map[string]any, error) {
    if err := c.send(map[string]any{"type": "get_status"}); err != nil {
        return nil, err
    }
    return c.recv()
}

func (c *Client) Echo(v any) (map[string]any, error) {
    if err := c.send(map[string]any{"type": "echo", "data": v}); err != nil {
        return nil, err
    }
    return c.recv()
}
