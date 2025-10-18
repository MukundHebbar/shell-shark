#include <stdio.h>
#include <stdlib.h>
#include <pthread.h>
#include <unistd.h>
#include <string.h>
#include <semaphore.h>
#include <time.h>

// --- Constants ---
#define BAKERY_CAPACITY 25
#define SOFA_CAPACITY 4
#define NUM_CHEFS 4
#define MAX_LINE_LEN 100

// --- Forward Declaration ---
typedef struct Customer Customer;

// --- Customer States for Handshake with Chef ---
typedef enum {
    WAITING_FOR_CAKE,
    CHEF_ASSIGNED,
    ORDER_PLACED,
    CAKE_READY,
    WAITING_FOR_PAYMENT_ACCEPTANCE,
    PAYMENT_ACCEPTED
} CustomerState;

// --- Customer Data Structure ---
struct Customer {
    int id;
    CustomerState state;
    pthread_t thread_id;
    pthread_mutex_t mutex;
    pthread_cond_t cond;
    Customer* next;
};

// --- Queues & Global State ---
Customer* baking_queue_head = NULL, *baking_queue_tail = NULL;
Customer* payment_queue_head = NULL, *payment_queue_tail = NULL;
int customers_in_bakery = 0, active_customer_threads = 0, eof_reached = 0;
time_t start_time;

// --- Synchronization Primitives ---
pthread_mutex_t bakery_stats_mutex, queue_mutex, cash_register_mutex, print_mutex;
pthread_cond_t work_available_cv;
sem_t sofa_sem;

// --- Function Prototypes ---
void enqueue(Customer** head, Customer** tail, Customer* cust);
Customer* dequeue(Customer** head, Customer** tail);
void print_log(const char* role, int id, const char* action, int customer_id_for_chef);
void* customer_thread_func(void* arg);
void* chef_thread_func(void* arg);

// --- Queue Management ---
void enqueue(Customer** h, Customer** t, Customer* c) { c->next=NULL; if(*t==NULL){*h=*t=c;}else{(*t)->next=c;*t=c;} }
Customer* dequeue(Customer** h, Customer** t) { if(*h==NULL){return NULL;} Customer* c=*h; *h=(*h)->next; if(*h==NULL){*t=NULL;} return c; }

// --- Utility Function ---
void print_log(const char* role, int id, const char* action, int customer_id_for_chef) {
    pthread_mutex_lock(&print_mutex);
    long current_time = time(NULL) - start_time;
    if (strcmp(role, "Chef") == 0 && customer_id_for_chef > 0) {
        printf("%ld %s %d %s %d\n", current_time, role, id, action, customer_id_for_chef);
    } else {
        printf("%ld %s %d %s\n", current_time, role, id, action);
    }
    fflush(stdout);
    pthread_mutex_unlock(&print_mutex);
}

// --- Thread Functions ---
void* customer_thread_func(void* arg) {
    Customer* me = (Customer*)arg;
    pthread_detach(pthread_self());

    print_log("Customer", me->id, "enters", 0); sleep(1);
    sem_wait(&sofa_sem);
    print_log("Customer", me->id, "sits", 0); sleep(1);

    // --- Request a Cake (Rendezvous with Chef) ---
    pthread_mutex_lock(&queue_mutex);
    enqueue(&baking_queue_head, &baking_queue_tail, me);
    pthread_cond_signal(&work_available_cv);
    pthread_mutex_unlock(&queue_mutex);

    pthread_mutex_lock(&me->mutex);
    me->state = WAITING_FOR_CAKE;
    while (me->state != CHEF_ASSIGNED) { pthread_cond_wait(&me->cond, &me->mutex); }

    print_log("Customer", me->id, "requests cake", 0); sleep(1);

    me->state = ORDER_PLACED;
    pthread_cond_signal(&me->cond);

    while (me->state != CAKE_READY) { pthread_cond_wait(&me->cond, &me->mutex); }
    pthread_mutex_unlock(&me->mutex);
    
    // --- Pay for the Cake (Simple Model) ---
    print_log("Customer", me->id, "pays", 0);
    sleep(1);

    pthread_mutex_lock(&queue_mutex);
    enqueue(&payment_queue_head, &payment_queue_tail, me);
    pthread_cond_signal(&work_available_cv);
    pthread_mutex_unlock(&queue_mutex);

    pthread_mutex_lock(&me->mutex);
    me->state = WAITING_FOR_PAYMENT_ACCEPTANCE;
    while (me->state != PAYMENT_ACCEPTED) { pthread_cond_wait(&me->cond, &me->mutex); }
    pthread_mutex_unlock(&me->mutex);

    // --- Leave the Bakery ---
    print_log("Customer", me->id, "leaves", 0);
    sem_post(&sofa_sem);

    pthread_mutex_lock(&bakery_stats_mutex);
    customers_in_bakery--; active_customer_threads--;
    if (eof_reached && active_customer_threads == 0) { pthread_cond_broadcast(&work_available_cv); }
    pthread_mutex_unlock(&bakery_stats_mutex);

    pthread_mutex_destroy(&me->mutex);
    pthread_cond_destroy(&me->cond);
    free(me);
    return NULL;
}

void* chef_thread_func(void* arg) {
    int chef_id = *(int*)arg;
    free(arg);
    while (1) {
        Customer* customer = NULL;
        int action_type = 0;
        pthread_mutex_lock(&queue_mutex);
        while (payment_queue_head == NULL && baking_queue_head == NULL) {
            pthread_mutex_lock(&bakery_stats_mutex);
            int should_terminate = (eof_reached && active_customer_threads == 0);
            pthread_mutex_unlock(&bakery_stats_mutex);
            if (should_terminate) { pthread_mutex_unlock(&queue_mutex); return NULL; }
            pthread_cond_wait(&work_available_cv, &queue_mutex);
        }

        if (payment_queue_head != NULL) {
            if (pthread_mutex_trylock(&cash_register_mutex) == 0) {
                customer = dequeue(&payment_queue_head, &payment_queue_tail);
                action_type = 1;
            }
        }
        if (action_type == 0 && baking_queue_head != NULL) {
            customer = dequeue(&baking_queue_head, &baking_queue_tail);
            action_type = 2;
        }
        pthread_mutex_unlock(&queue_mutex);

        if (customer != NULL) {
            if (action_type == 1) { // Accept Payment
                print_log("Chef", chef_id, "accepts payment for Customer", customer->id);
                sleep(2);
                pthread_mutex_lock(&customer->mutex);
                customer->state = PAYMENT_ACCEPTED;
                pthread_cond_signal(&customer->cond);
                pthread_mutex_unlock(&customer->mutex);
                pthread_mutex_unlock(&cash_register_mutex);
            } else if (action_type == 2) { // Bake Cake
                pthread_mutex_lock(&customer->mutex);
                customer->state = CHEF_ASSIGNED;
                pthread_cond_signal(&customer->cond);
                while (customer->state != ORDER_PLACED) { pthread_cond_wait(&customer->cond, &customer->mutex); }
                print_log("Chef", chef_id, "bakes for Customer", customer->id);
                sleep(2);
                customer->state = CAKE_READY;
                pthread_cond_signal(&customer->cond);
                pthread_mutex_unlock(&customer->mutex);
            }
        }
    }
    return NULL;
}

int main() {
    start_time = time(NULL);
    pthread_mutex_init(&bakery_stats_mutex, NULL);
    pthread_mutex_init(&queue_mutex, NULL);
    pthread_mutex_init(&cash_register_mutex, NULL);
    pthread_mutex_init(&print_mutex, NULL);
    pthread_cond_init(&work_available_cv, NULL);
    sem_init(&sofa_sem, 0, SOFA_CAPACITY);

    pthread_t chef_threads[NUM_CHEFS];
    for (int i = 0; i < NUM_CHEFS; ++i) {
        int* chef_id = malloc(sizeof(int)); *chef_id = i + 1;
        pthread_create(&chef_threads[i], NULL, chef_thread_func, chef_id);
    }

    char line[MAX_LINE_LEN];
    int arrival_time, customer_id;
    while (fgets(line, sizeof(line), stdin)) {
        if (strstr(line, "<EOF>")) break;
        if (sscanf(line, "%d Customer %d", &arrival_time, &customer_id) == 2) {
            while ((time(NULL) - start_time) < arrival_time) usleep(10000);
            pthread_mutex_lock(&bakery_stats_mutex);
            if (customers_in_bakery >= BAKERY_CAPACITY) {
                print_log("Customer", customer_id, "turned away (bakery full)", 0);
                pthread_mutex_unlock(&bakery_stats_mutex); continue;
            }
            customers_in_bakery++; active_customer_threads++;
            pthread_mutex_unlock(&bakery_stats_mutex);
            Customer* new_cust = (Customer*)malloc(sizeof(Customer));
            new_cust->id = customer_id;
            pthread_mutex_init(&new_cust->mutex, NULL);
            pthread_cond_init(&new_cust->cond, NULL);
            pthread_create(&new_cust->thread_id, NULL, customer_thread_func, new_cust);
        }
    }

    pthread_mutex_lock(&bakery_stats_mutex); eof_reached = 1; pthread_mutex_unlock(&bakery_stats_mutex);
    pthread_cond_broadcast(&work_available_cv);
    for (int i = 0; i < NUM_CHEFS; ++i) pthread_join(chef_threads[i], NULL);
    
    pthread_mutex_destroy(&bakery_stats_mutex);
    pthread_mutex_destroy(&queue_mutex);
    pthread_mutex_destroy(&cash_register_mutex);
    pthread_mutex_destroy(&print_mutex);
    pthread_cond_destroy(&work_available_cv);
    sem_destroy(&sofa_sem);
    return 0;
}