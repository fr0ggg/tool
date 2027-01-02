-- FUNGO (stella C): il fungo saltella verso il nemico piu' vicino ("BOING!"), e a ogni atterraggio
-- sbuffa spore di un colore diverso. Arrivato vicino si gonfia tremando (cerchio viola: "PFFF...") e
-- scoppia in una nuvola di spore arcobaleno: chi ci finisce dentro vede doppio (sfarfalla e gli girano
-- i "??" attorno alla testa) e cammina a zig-zag, barcollando a destra e a sinistra. Poi il fungo
-- torna piccolo e sparisce sottoterra.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SPORES = {
		Color3.fromRGB(255, 120, 200),
		Color3.fromRGB(120, 230, 255),
		Color3.fromRGB(190, 255, 110),
		Color3.fromRGB(255, 220, 90),
	}
	local PURPLE = Color3.fromRGB(190, 110, 255)

	-- barcollare a zig-zag (spinte a destra e a sinistra)
	local function zigzag(t, dir)
		local side = Vector3.new(-dir.Z, 0, dir.X)
		S.anim(2.4, function(a, dt)
			if t.alive then
				local s = math.sin(a * math.pi * 6) >= 0 and 1 or -1
				G.pull(t, side * (s * 7 * dt))
			end
		end)
	end

	local function run(rec, spot, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, PURPLE)
		local sz = math.clamp(item.size or 1, 0.8, 1.6)
		local shroom = S.model(item, { height = 2.2 * sz })
		S.remove(shroom, 6)
		local pos = S.ground(spot)
		S.place(shroom, S.face(pos, dir))
		S.fx("spawn", { pos = pos, r = 2, c = SPORES[1] })
		S.say(shroom, "BOING!", SPORES[1], 0.6)

		local e = S.enemy(u, 40)
		local goal = e and S.ground(G.pos(e) - G.flatDir(pos, G.pos(e)) * 3) or S.ground(pos + dir * 10)
		local hops = {}
		for i = 1, 3 do
			hops[i] = S.ground(pos:Lerp(goal, i / 3))
		end

		-- 1) tre saltelli, ogni atterraggio sbuffa spore colorate
		local function hop(i)
			if i > 3 then
				return
			end
			local from = i == 1 and pos or hops[i - 1]
			local to = hops[i]
			local face = G.flatDir(from, to)
			S.anim(0.5, function(a)
				if shroom.Parent then
					local p = from:Lerp(to, a) + UP * (3 * 4 * a * (1 - a))
					S.place(shroom, S.face(p, face))
				end
			end, function()
				if not (shroom.Parent and S.alive(rec)) then
					return
				end
				S.show("smoke", to, { c = SPORES[(i % 4) + 1], n = 5 })
				S.fx("poof", { pos = to, r = 2, c = SPORES[(i % 4) + 1] })
				hop(i + 1)
			end)
		end
		hop(1)

		-- 2) si gonfia e scoppia
		S.seq({
			{ 1.6, function()
				if not (shroom.Parent and S.alive(rec)) then
					return
				end
				S.say(shroom, "PFFF...", c, 0.8)
				S.warn(goal, 7 * sz, 0.8, c)
				S.grow(shroom, 1, 1.6, 0.8)
			end },
			{ 2.4, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.fx("cloud", { pos = goal, r = 7 * sz, c = c, time = 2 })
				S.show("confetti", goal + UP * 2, { c = SPORES[2], c2 = SPORES[1], n = 30 })
				S.show("label", goal + UP * 4, { tx = "SPORE!", c = SPORES[3] })
				local list = G.targets(u.team, goal, 7 * sz)
				S.hit(u, goal, 7 * sz, 7 * k, { knock = 8, fx = item.fx, bag = rec })
				for i = 1, #list do
					local t = list[i].u
					S.status(t, "confuse", 3, 1, u)
					S.show("glitch", t, { c = SPORES[(i % 4) + 1], dur = 2.5 })
					S.show("glyphs", t, { tx = "??", c = SPORES[4], n = 4, mode = "orbit", dur = 2.5 })
					zigzag(t, G.flatDir(G.pos(u), G.pos(t)))
				end
				if shroom.Parent then
					S.grow(shroom, 1.6, 1, 0.4)
				end
			end },
			-- 3) un ultimo sbuffo per chi e' rimasto nella nuvola
			{ 3.6, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.show("smoke", goal, { c = SPORES[1], n = 4 })
				S.hit(u, goal, 6 * sz, 3 * k, { knock = 0, fx = item.fx, bag = rec })
			end },
			{ 4.6, function()
				if shroom.Parent then
					local cf = S.cf(shroom)
					S.anim(0.5, function(a)
						if shroom.Parent then
							S.place(shroom, cf - UP * (2.5 * sz * a))
						end
					end, function()
						S.remove(shroom)
					end)
					S.fx("poof", { pos = goal, r = 2, c = SPORES[3] })
				end
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			rec.life = 5.5
			rec.expires = G.now() + 5.5
			spot = spot or S.front(u, 6)
			dir = dir or S.dir(u)
			S.seq({
				{ 0.1, function()
					if S.alive(rec) and u.alive then
						run(rec, spot, dir)
					end
				end },
			})
		end,
	}
end
