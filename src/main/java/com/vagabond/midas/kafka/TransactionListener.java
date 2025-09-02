package com.vagabond.midas.kafka;

import com.vagabond.midas.model.Transaction;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.kafka.annotation.KafkaListener;
import org.springframework.stereotype.Component;

import java.util.ArrayList;
import java.util.List;

@Component
public class TransactionListener {

    private final List<Transaction> received = new ArrayList<>();
    private final ObjectMapper mapper = new ObjectMapper();

    @Value("${kafka.topic:transactions}")
    private String topic;

    @KafkaListener(topics = "${kafka.topic:transactions}", groupId = "midas-group")
    public void onMessage(String payload) {
        try {
            Transaction tx = mapper.readValue(payload, Transaction.class);
            synchronized (received) {
                received.add(tx);
            }
        } catch (Exception e) {
            // log and ignore to allow test to proceed; tests will fail if not received
            System.err.println("Failed to deserialize transaction payload: " + e.getMessage());
        }
    }

    public List<Transaction> getReceived() {
        synchronized (received) {
            return new ArrayList<>(received);
        }
    }
}
