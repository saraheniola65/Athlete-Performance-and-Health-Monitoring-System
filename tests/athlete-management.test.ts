import { describe, it, expect, beforeEach } from "vitest"

describe("Athlete Management Contract", () => {
  let contractState
  let mockPrincipals
  
  beforeEach(() => {
    // Mock contract state
    contractState = {
      athletes: new Map(),
      athletePrincipals: new Map(),
      authorizedOfficials: new Map(),
      nextAthleteId: 1,
    }
    
    // Mock principals for testing
    mockPrincipals = {
      owner: "SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7",
      athlete1: "SP3FBR2AGK5H9QBDH3EEN6DF8EK8JY7RX8QJ5SVTE",
      athlete2: "SP1HTBVD3JG9C05J7HBJTHGR0GGW7KX975CN0QKK",
      official: "SP2D5BGGJ956A635JG7CJQ59FTRFRB0893514EZPJ",
    }
  })
  
  describe("Athlete Registration", () => {
    it("should register a new athlete successfully", () => {
      const athleteData = {
        name: "John Doe",
        age: 25,
        sport: "Swimming",
        email: "john.doe@email.com",
        phone: "+1234567890",
        nationality: "USA",
      }
      
      // Simulate contract call
      const result = registerAthlete(athleteData, mockPrincipals.athlete1)
      
      expect(result.success).toBe(true)
      expect(result.athleteId).toBe(1)
      expect(contractState.athletes.get(1)).toMatchObject({
        name: athleteData.name,
        age: athleteData.age,
        sport: athleteData.sport,
        status: "active",
      })
    })
    
    it("should reject registration with invalid age", () => {
      const athleteData = {
        name: "Jane Doe",
        age: 5, // Invalid age
        sport: "Tennis",
        email: "jane@email.com",
        phone: "+1234567890",
        nationality: "Canada",
      }
      
      const result = registerAthlete(athleteData, mockPrincipals.athlete1)
      
      expect(result.success).toBe(false)
      expect(result.error).toBe("ERR-INVALID-INPUT")
    })
    
    it("should reject duplicate registration for same principal", () => {
      const athleteData = {
        name: "John Doe",
        age: 25,
        sport: "Swimming",
        email: "john@email.com",
        phone: "+1234567890",
        nationality: "USA",
      }
      
      // First registration
      registerAthlete(athleteData, mockPrincipals.athlete1)
      
      // Attempt duplicate registration
      const result = registerAthlete(athleteData, mockPrincipals.athlete1)
      
      expect(result.success).toBe(false)
      expect(result.error).toBe("ERR-ATHLETE-ALREADY-EXISTS")
    })
  })
  
  describe("Profile Management", () => {
    beforeEach(() => {
      // Register test athlete
      registerAthlete(
          {
            name: "Test Athlete",
            age: 22,
            sport: "Running",
            email: "test@email.com",
            phone: "+1111111111",
            nationality: "UK",
          },
          mockPrincipals.athlete1,
      )
    })
    
    it("should update athlete profile successfully", () => {
      const updatedData = {
        name: "Updated Name",
        age: 23,
        sport: "Marathon",
        email: "updated@email.com",
        phone: "+2222222222",
        nationality: "UK",
      }
      
      const result = updateAthleteProfile(1, updatedData, mockPrincipals.athlete1)
      
      expect(result.success).toBe(true)
      expect(contractState.athletes.get(1).name).toBe("Updated Name")
      expect(contractState.athletes.get(1).age).toBe(23)
    })
    
    it("should reject unauthorized profile updates", () => {
      const updatedData = {
        name: "Unauthorized Update",
        age: 25,
        sport: "Swimming",
        email: "hack@email.com",
        phone: "+9999999999",
        nationality: "XX",
      }
      
      const result = updateAthleteProfile(1, updatedData, mockPrincipals.athlete2)
      
      expect(result.success).toBe(false)
      expect(result.error).toBe("ERR-NOT-AUTHORIZED")
    })
  })
  
  describe("Status Management", () => {
    beforeEach(() => {
      registerAthlete(
          {
            name: "Test Athlete",
            age: 22,
            sport: "Running",
            email: "test@email.com",
            phone: "+1111111111",
            nationality: "UK",
          },
          mockPrincipals.athlete1,
      )
      
      // Authorize official
      contractState.authorizedOfficials.set(mockPrincipals.official, { authorized: true })
    })
    
    it("should allow authorized official to update status", () => {
      const result = updateAthleteStatus(1, "suspended", mockPrincipals.official)
      
      expect(result.success).toBe(true)
      expect(contractState.athletes.get(1).status).toBe("suspended")
    })
    
    it("should reject status update from unauthorized user", () => {
      const result = updateAthleteStatus(1, "suspended", mockPrincipals.athlete2)
      
      expect(result.success).toBe(false)
      expect(result.error).toBe("ERR-NOT-AUTHORIZED")
    })
    
    it("should reject invalid status values", () => {
      const result = updateAthleteStatus(1, "invalid-status", mockPrincipals.official)
      
      expect(result.success).toBe(false)
      expect(result.error).toBe("ERR-INVALID-STATUS")
    })
  })
  
  // Mock functions to simulate contract behavior
  function registerAthlete(data, sender) {
    if (data.age < 10 || data.age > 80) {
      return { success: false, error: "ERR-INVALID-INPUT" }
    }
    
    if (contractState.athletePrincipals.has(sender)) {
      return { success: false, error: "ERR-ATHLETE-ALREADY-EXISTS" }
    }
    
    const athleteId = contractState.nextAthleteId++
    contractState.athletes.set(athleteId, {
      ...data,
      status: "active",
      registrationDate: Date.now(),
      registeredBy: sender,
    })
    contractState.athletePrincipals.set(sender, athleteId)
    
    return { success: true, athleteId }
  }
  
  function updateAthleteProfile(athleteId, data, sender) {
    const athlete = contractState.athletes.get(athleteId)
    if (!athlete) {
      return { success: false, error: "ERR-ATHLETE-NOT-FOUND" }
    }
    
    if (athlete.registeredBy !== sender && !contractState.authorizedOfficials.has(sender)) {
      return { success: false, error: "ERR-NOT-AUTHORIZED" }
    }
    
    contractState.athletes.set(athleteId, { ...athlete, ...data })
    return { success: true }
  }
  
  function updateAthleteStatus(athleteId, status, sender) {
    const validStatuses = ["active", "inactive", "suspended", "retired"]
    if (!validStatuses.includes(status)) {
      return { success: false, error: "ERR-INVALID-STATUS" }
    }
    
    const athlete = contractState.athletes.get(athleteId)
    if (!athlete) {
      return { success: false, error: "ERR-ATHLETE-NOT-FOUND" }
    }
    
    if (!contractState.authorizedOfficials.has(sender) && sender !== mockPrincipals.owner) {
      return { success: false, error: "ERR-NOT-AUTHORIZED" }
    }
    
    athlete.status = status
    return { success: true }
  }
})
