import { buildModule } from "@nomicfoundation/hardhat-ignition/modules";

const EventFactoryModule = buildModule("EventFactoryModule", (m) => {
  const eventFactory = m.contract("EventFactory", []);

  return { eventFactory };
});

export default EventFactoryModule;