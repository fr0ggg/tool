-- COCCODRILLO GONFIABILE (stella P, mount): il coccodrillo di plastica che carica e spruzza resta. Ogni
-- tanto pero' si BUCA: "SSSSS...", gli salta via il tappo della valvola dalla coda e lui trema tutto
-- puntato verso il nemico (la corsia blu e' l'avviso). Poi "PFFFRRRT!": parte a razzo spinto dall'aria,
-- travolge chi c'e' sulla corsia e si schianta. Arriva una pompa a pedale: "PUF! PUF!", e lui si rigonfia.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local AIR = Color3.fromRGB(220, 240, 255)
	local LEN = 22

	local function jet(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cG = item.colors[1] or Color3.fromRGB(120, 210, 90)
		local cY = item.colors[2] or Color3.fromRGB(250, 220, 60)
		local c = G.fxColor(item.fx, Color3.fromRGB(70, 160, 240))
		S.hold(me, 3.4)
		local A = S.ground(me.pos)
		local d = G.flatDir(A, G.pos(t))
		if d.Magnitude < 0.1 then
			d = me.facing or Vector3.new(0, 0, -1)
		end
		me.facing = d
		local B = A + d * LEN
		local h = S.height(model)
		local L = 3.4
		local cap = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 0.9, 0.9), color = cY, life = L })
		local pump = S.part({ size = Vector3.new(1.6, 0.6, 2.4), color = cY, transp = 1, life = L })
		local hose = S.part({ size = Vector3.new(0.25, 0.25, 1), color = Color3.fromRGB(40, 40, 40), transp = 1, life = L })
		local st = { shake = 0, fly = false, pump = false }
		local tail = A - d * (h * 0.9) + UP * h * 0.4
		cap.CFrame = CFrame.new(tail)
		S.say(model, "SSSSS...", AIR, 0.8)
		S.fly(cap, tail, tail - d * 6 + UP * 1, 0.6, 5)
		S.show("smoke", tail, { c = AIR, n = 4 })
		-- avviso: tre cerchi lungo la corsia
		for i = 1, 3 do
			S.warn(A + d * (LEN * i / 3 - 2), 4, 0.85, c)
		end
		S.loop(function(dt, tt)
			if not (model.Parent and me.alive) then
				return false
			end
			if st.shake > 0 then
				local side = Vector3.new(-d.Z, 0, d.X)
				me.pos = A + side * math.sin(tt * 60) * 0.25 * st.shake
			end
			if st.pump and pump.Parent then
				local pp = me.pos - Vector3.new(-d.Z, 0, d.X) * 4
				pump.CFrame = S.face(S.ground(pp) + UP * (0.3 + math.abs(math.sin(tt * 9)) * 0.6), d)
				local a, b = pump.Position, me.pos + UP * h * 0.3
				hose.Size = Vector3.new(0.25, 0.25, math.max(0.1, (b - a).Magnitude))
				hose.CFrame = CFrame.lookAt((a + b) / 2, b)
			end
			return tt < L - 0.05
		end, L)
		S.anim(0.85, function(a)
			st.shake = a
		end)
		local seen = {}
		G.after(0.9, function()
			if not (S.alive(rec) and me.alive) then
				return
			end
			st.shake = 0
			S.say(model, "PFFFRRRT!", cG, 0.7)
			local last = A
			S.anim(0.55, function(a)
				if not me.alive then
					return
				end
				local p = A:Lerp(B, a) + UP * math.sin(a * math.pi) * 1.2
				me.pos = p
				S.show("smoke", p - d * h + UP * 1, { c = AIR, n = 1 })
				S.sweep(me, last, p, 3.5, 8 * k, { knock = 18, up = 10, fx = item.fx, bag = rec }, seen)
				last = p
			end, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.show("label", B + UP * 6, { tx = "SBONK!", c = cG, size = 1.3 })
				S.fx("thud", { pos = B, r = 4 })
				S.warn(B, 4, 0.5, c)
			end)
		end, "coccodrillo razzo")
		G.after(2.0, function()
			if not (S.alive(rec) and me.alive) then
				return
			end
			S.hit(me, B, 4, 4 * k, { knock = 10, fx = item.fx, bag = rec })
			st.pump = true
			pump.Transparency = 0
			hose.Transparency = 0
			S.say(model, "PUF! PUF!", cY, 0.9)
			S.show("sparkle", model, { c = AIR, n = 8 })
		end, "coccodrillo pompa")
		G.after(3.0, function()
			S.fade(pump, 0.3)
			S.fade(hose, 0.3)
			S.fade(cap, 0.3)
		end, "coccodrillo via")
		return true
	end

	return {
		onUnit = function(u, rec)
			if not u.model then
				return
			end
			u.special = {
				every = 6,
				range = 20,
				pause = 3.4,
				next = G.now() + 0.3,
				fn = function(me, t)
					return jet(me, t, rec)
				end,
			}
		end,
	}
end
