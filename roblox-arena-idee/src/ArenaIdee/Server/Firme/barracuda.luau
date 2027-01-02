-- BARRACUDA (stella I, summon): i tre siluri con i denti mordono come sempre, ma vanno matti per le cose
-- che luccicano. Ogni tanto sopra la testa del nemico compare un cucchiaino d'argento che gira, "BLING!":
-- i barracuda si piazzano attorno a lui a stella e restano immobili a fissarlo ("..."), mentre a terra
-- si accendono le loro corsie (l'avviso). Poi scattano tutti nello stesso istante, "ZAC ZAC ZAC!", e lo
-- attraversano incrociandosi al centro come frecce. Il cucchiaino fa "TING!" e sparisce.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SILVER = Color3.fromRGB(215, 220, 230)
	local STEEL = Color3.fromRGB(90, 100, 120)
	local R = 12

	local function ambush(me, t, rec)
		if rec.agguato or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, Color3.fromRGB(120, 220, 255))
		rec.agguato = true
		local pack = { me }
		for i = 1, #rec.units do
			local o = rec.units[i]
			if o ~= me and o.alive and o.model and o.model.Parent and #pack < 3 then
				pack[#pack + 1] = o
			end
		end
		for i = 1, #pack do
			S.hold(pack[i], 2.2)
		end
		local P = S.ground(G.pos(t))
		local d = G.flatDir(me.pos, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		-- il cucchiaino che luccica
		local spoon = S.part({ size = Vector3.new(0.8, 0.15, 1.6), color = SILVER, mat = "Metal", life = 2, cf = CFrame.new(P + UP * 7) })
		S.loop(function(dt, tt)
			if not spoon.Parent then
				return false
			end
			spoon.CFrame = CFrame.new(P + UP * (7 + math.sin(tt * 5) * 0.3)) * CFrame.Angles(0, tt * 8, 0.4)
			return true
		end, 2)
		S.show("label", P + UP * 9, { tx = "BLING!", c = SILVER, size = 0.9 })
		S.show("sparkle", P + UP * 7, { c = SILVER, n = 6 })
		local lanes = {}
		for i = 1, #pack do
			local o = pack[i]
			local v = CFrame.Angles(0, math.pi + (i - 1) * math.pi * 2 / 3, 0):VectorToWorldSpace(d)
			lanes[i] = v
			local from, h0 = o.pos, o.hover or 0
			local to = P + v * R
			S.anim(0.45, function(a)
				if o.alive then
					o.pos = from:Lerp(to, a)
					o.hover = h0 + (2 - h0) * a
					o.facing = -v
				end
			end, function()
				if o.alive and o.model then
					S.say(o.model, "...", STEEL, 0.7)
				end
			end)
		end
		S.seq({
			{ 0.5, function()
				if not S.alive(rec) then
					return
				end
				for i = 1, #pack do
					local v = lanes[i]
					S.fx("line", { c = c, from = P + v * R + UP * 0.2, to = P - v * R + UP * 0.2, w = 0.8 })
				end
				S.warn(P, 3, 0.85, c)
			end },
			-- tutti insieme: ZAC ZAC ZAC
			{ 1.35, function()
				if not S.alive(rec) then
					return
				end
				S.show("label", P + UP * 5, { tx = "ZAC ZAC ZAC!", c = c, size = 1.2 })
				for i = 1, #pack do
					local o = pack[i]
					if o.alive then
						local v = lanes[i]
						local A, B = P + v * R, P - v * R
						local seen, last = {}, A + UP * 2
						S.anim(0.22, function(a)
							if not o.alive then
								return
							end
							o.pos = A:Lerp(B, a)
							o.facing = -v
							local p = o.pos + UP * 2
							S.sweep(o, last, p, 2, 4 * k, { knock = 15, fx = item.fx, bag = rec }, seen)
							last = p
						end)
					end
				end
			end },
			{ 1.6, function()
				if spoon.Parent then
					S.show("label", P + UP * 8, { tx = "TING!", c = SILVER, size = 0.7 })
					S.fx("pop", { c = SILVER, pos = P + UP * 7, r = 1 })
					S.remove(spoon)
				end
			end },
			{ 2.2, function()
				for i = 1, #pack do
					S.release(pack[i])
				end
				rec.agguato = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			rec.barN = (rec.barN or 0) + 1
			u.special = {
				every = 8,
				range = 30,
				pause = 2.2,
				next = G.now() + 0.5 + (rec.barN - 1) * 0.2,
				fn = function(me, t)
					return ambush(me, t, rec)
				end,
			}
		end,
	}
end
