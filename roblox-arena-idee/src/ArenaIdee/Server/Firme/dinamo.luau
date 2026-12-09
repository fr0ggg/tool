-- DINAMO (stella I, aura): le scintille per chi ti sta vicino restano. In piu' accanto a te gira una
-- ruota con una LAMPADINA sopra: piu' corri e piu' la ruota gira veloce, la barra "CARICA" si riempie e
-- la lampadina si accende sempre di piu'. "DING!": la lampadina punta il nemico (cerchio giallo = avviso)
-- e scarica tutta la corrente con un fulmine, "ZAP!" (piu' forte se hai corso), poi scoppia: "POP!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YELLOW = Color3.fromRGB(255, 230, 90)
	local GLASS = Color3.fromRGB(230, 235, 240)

	local function charge(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, YELLOW)
		local wheel = S.model(item, { height = 2.4 })
		S.remove(wheel, 2.6)
		local bulb = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = GLASS, mat = "Glass", transp = 0.5, life = 2.6 })
		local socket = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 0.7, 0.7), color = item.colors[2] or Color3.fromRGB(180, 180, 190), mat = "Metal", life = 2.6 })
		S.show("meter", u, { tx = "CARICA", c = c, dur = 1.4 })
		S.say(u.model, "PEDALA!", c, 0.7)
		local last = G.pos(u)
		local run = 0
		local spin = 0
		local lvl = 0
		local B = G.pos(u)
		S.loop(function(dt, t)
			if not (u.alive and bulb.Parent) then
				return false
			end
			local p = G.pos(u)
			local moved = Vector3.new(p.X - last.X, 0, p.Z - last.Z).Magnitude
			last = p
			if t < 1.4 then
				run = run + moved
			end
			lvl = math.min(1, 0.35 * math.min(1, t / 1.4) + run / 20)
			spin = spin + dt * (6 + moved / math.max(dt, 0.01) * 0.6)
			local look = u.root.CFrame.LookVector
			local W = p - u.root.CFrame.RightVector * 3 + UP * 0.4
			if wheel.Parent then
				S.place(wheel, S.face(W, look) * CFrame.Angles(spin, 0, 0))
			end
			B = W + UP * 2.6
			socket.CFrame = CFrame.new(B - UP * 0.8) * CFrame.Angles(0, 0, math.pi / 2)
			bulb.CFrame = CFrame.new(B)
			bulb.Transparency = 0.5 - 0.45 * lvl
			bulb.Color = GLASS:Lerp(c, lvl)
			bulb.Material = lvl > 0.6 and Enum.Material.Neon or Enum.Material.Glass
			if math.floor(t * 6) ~= math.floor((t - dt) * 6) then
				S.show("sparkle", B, { c = c, n = 1 + math.floor(lvl * 3) })
			end
			return t < 2.5
		end, 2.6)
		-- DING: la lampadina punta il nemico
		local P = nil
		G.after(0.7, function()
			if not u.alive then
				return
			end
			local e = S.enemy(u, 40)
			if not e then
				return
			end
			P = S.ground(G.pos(e))
			S.say(bulb, "DING!", c, 0.6)
			S.warn(P, 3.3, 0.8, c)
		end, "dinamo mira")
		-- ZAP: scarica la corrente
		G.after(1.5, function()
			if not (u.alive and P) then
				return
			end
			local big = lvl >= 0.75
			S.fx("bolt", { big = big, c = c, from = B, to = P + UP })
			S.show("label", P + UP * 5, { tx = big and "SUPER ZAP!" or "ZAP!", c = c, size = big and 1.3 or 1 })
			S.flash(P, c, 4)
			S.hit(u, P, 3.3, (6 + 7 * lvl) * k, { knock = 25, stun = 0.4 + 0.6 * lvl, fx = item.fx, bag = bag })
		end, "dinamo zap")
		-- POP: la lampadina scoppia
		G.after(2.1, function()
			if bulb.Parent then
				S.show("props", B, { c = GLASS, n = 6, mode = "ball" })
				S.show("label", B + UP * 2, { tx = "POP!", c = Color3.new(1, 1, 1), size = 0.8 })
				S.remove(bulb)
			end
		end, "dinamo pop")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			charge(ps, item)
		end,
	}
end
