-- FOLLOWER (stella G, evocazione): i follower arrivano e si buttano sui nemici come sempre. Ma prima fanno
-- il CROWD SURFING: corrono tutti attorno al nemico piu' vicino gridando "LO PRENDIAMO NOI!", alzano le
-- braccia ("SU LE MANI!", cerchio d'avviso)... e lo sollevano in aria sopra le loro teste, passandoselo di
-- mano in mano mentre saltellano: "IN TRIONFO!". Poi lo lasciano cadere e tornano ad attaccare.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 120, 190)
	local SKY = Color3.fromRGB(100, 190, 255)

	local function arms(units, rot)
		for i = 1, #units do
			local v = units[i]
			if v.alive and v.model and v.model.Parent then
				S.pose(v.model, "ArmL", rot, 0.2)
				S.pose(v.model, "ArmR", rot, 0.2)
			end
		end
	end

	return {
		onSpawn = function(rec)
			local units = rec.units or {}
			local A = units[1]
			if not (A and A.model) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[1] or PINK)
			local c2 = item.colors[2] or SKY
			local R = 4.5
			local P
			for i = 1, #units do
				S.hold(units[i], 2.8)
			end
			S.seq({
				{ 0.05, function() local n=0 for i=1,#units do if units[i].alive then n=n+1 end end G.report("DBG005", n .. " " .. tostring(S.alive(rec))) end },
				{ 0.5, function() local n=0 for i=1,#units do if units[i].alive then n=n+1 end end G.report("DBG05", n .. " " .. tostring(S.alive(rec))) end },
				{ 1.2, function() local n=0 for i=1,#units do if units[i].alive then n=n+1 end end G.report("DBG12", n .. " " .. tostring(S.alive(rec)) .. " exp " .. tostring((rec.expires or 0) - G.now()) .. " hp " .. tostring(units[1].hp)) end },
				{ 1.4, function() local n=0 for i=1,#units do if units[i].alive then n=n+1 end end G.report("DBG14", n .. " " .. tostring(S.alive(rec)) .. " exp " .. tostring((rec.expires or 0) - G.now()) .. " hp " .. tostring(units[1].hp)) end },
				{ 1.0, function() local n=0 for i=1,#units do if units[i].alive then n=n+1 end end G.report("DBG10", n .. " " .. tostring(S.alive(rec)) .. " hp " .. tostring(units[1].hp)) end },
				{ 0.3, function()
					local src = S.owner(rec) or A
					local e = S.alive(rec) and S.enemy(src, 50)
					if not e then
						return
					end
					P = S.ground(G.pos(e))
					S.say(A.model, "LO PRENDIAMO NOI!", c, 0.9)
					-- tutti di corsa in cerchio attorno al nemico
					for i = 1, #units do
						local v = units[i]
						if v.alive and v.pos then
							local ang = i * math.pi * 2 / #units
							local slot = P + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 3.2
							local from = v.pos
							S.anim(0.45, function(a)
								if v.alive then
									v.pos = S.ground(from:Lerp(slot, a))
									v.hover = math.abs(math.sin(a * math.pi * 3)) * 0.8
									v.facing = G.flatDir(v.pos, P)
								end
							end)
						end
					end
				end },
				{ 0.8, function()
					if not (P and S.alive(rec)) then
						return
					end
					S.warn(P, R, 0.8, c)
					arms(units, CFrame.Angles(math.rad(170), 0, 0))
					S.show("bubble", P + UP * 6, { tx = "SU LE MANI!", c = c2 })
				end },
				{ 1.6, function()
					local oo = S.owner(rec)
					G.report("DBGF", tostring(P) .. " " .. tostring(S.alive(rec)) .. " " .. tostring(oo and oo.alive) .. " " .. tostring(A.alive) .. " " .. #units)
					if not (P and S.alive(rec)) then
						return
					end
					local att = S.owner(rec)
					if not (att and att.alive) then
						att = A.alive and A or nil
					end
					if not att then
						return
					end
					S.show("label", P + UP * 7, { tx = "IN TRIONFO!", c = c, size = 1.2 })
					S.show("confetti", P + UP * 5, { c = c, c2 = c2, n = 16 })
					local _, list = S.hit(att, P, R, 10 * k, { knock = 6, up = 38, fx = item.fx, bag = rec })
					for j = 1, #(list or {}) do
						S.status(list[j].u, "lift", 0.9, 1, att)
						S.show("bubble", list[j].u, { tx = "MOLLATEMI!", c = c2 })
					end
					-- saltellano a tempo passandoselo
					S.anim(0.9, function(a)
						for i = 1, #units do
							local v = units[i]
							if v.alive then
								v.hover = math.abs(math.sin(a * math.pi * 4 + i)) * 1.2
							end
						end
					end)
				end },
				{ 2.6, function()
					arms(units, CFrame.new())
					for i = 1, #units do
						if units[i].alive then
							units[i].hover = 0
						end
						S.release(units[i])
					end
				end },
			})
		end,
	}
end
