-- VESPA (stella E, evocazione): lo sciame punge come sempre, ma la vespa capo ogni tanto sceglie un
-- nemico e gli ronza attorno a zig-zag per due secondi, con un ronzio sempre piu' forte ("bz...",
-- "BZZZ", "BZZZZZZ!") e un cerchio giallo sotto di lui alla fine (l'avviso). Poi punge: il
-- pungiglione gli resta piantato addosso e lui saltella sul posto tre volte ("AHI! AHI! AHI!"),
-- mentre due vespette nuove escono dal nulla e lo inseguono per pizzicarlo ancora.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YELLOW = Color3.fromRGB(255, 205, 30)
	local BLACK = Color3.fromRGB(30, 25, 20)
	local BUZZ = { "bz...", "BZZZ", "BZZZZZZ!" }

	-- due vespette che inseguono il punto per 1,6 s e pizzicano alla fine
	local function chasers(me, t, rec, k, c)
		for j = 1, 2 do
			local body = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.6, 1), color = YELLOW, neon = true, life = 2 })
			local band = S.part({ size = Vector3.new(0.85, 0.65, 0.2), color = BLACK, life = 2 })
			local p = G.pos(t) + Vector3.new(j == 1 and -6 or 6, 4, 0)
			S.anim(1.6, function(a, dt)
				if not (body.Parent and t.alive) then
					return
				end
				local goal = G.pos(t) + Vector3.new(math.cos(a * 20 + j * 3) * 1.5, 1.5, math.sin(a * 20 + j * 3) * 1.5)
				p = p:Lerp(goal, math.min(1, dt * 5))
				body.CFrame = CFrame.lookAt(p, goal)
				band.CFrame = body.CFrame
			end, function()
				if body.Parent and t.alive and (G.pos(t) - p).Magnitude < 5 and S.alive(rec) then
					S.hitOne(me, t, 3 * k, { knock = 5, fx = rec.item.fx, bag = rec })
					S.show("label", t, { tx = "PIC!", c = c, size = 0.5 })
				end
				S.remove(body)
				S.remove(band)
			end)
		end
	end

	local function zigzag(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local k = S.mul(rec.item)
		local c = G.fxColor(rec.item.fx, YELLOW)
		S.hold(me, 2.9)
		for i = 1, 3 do
			S.seq({ { (i - 1) * 0.65, function()
				if model.Parent then
					S.say(model, BUZZ[i], c, 0.6)
				end
			end } })
		end
		S.seq({ { 1.4, function()
			if t.alive then
				S.warn(S.ground(G.pos(t)), 3, 0.6, c)
			end
		end } })
		S.anim(2, function(a)
			if not (me.alive and t.alive) then
				return
			end
			local tp = G.pos(t)
			local ang = a * math.pi * 6
			local rr = 3.5 + math.sin(a * 60) * 1.2
			me.pos = S.ground(tp + Vector3.new(math.cos(ang) * rr, 0, math.sin(ang) * rr))
			me.facing = G.flatDir(me.pos, tp)
		end, function()
			if not (me.alive and t.alive and S.alive(rec)) then
				return
			end
			if (G.pos(t) - me.pos).Magnitude > 8 then
				return
			end
			S.hitOne(me, t, 8 * k, { knock = 10, fx = rec.item.fx, bag = rec })
			S.show("label", t, { tx = "ZAC!", c = c })
			local sting = S.part({ size = Vector3.new(0.2, 0.2, 1.2), color = BLACK, life = 1.6 })
			S.anim(1.5, function()
				if sting.Parent and t.alive then
					sting.CFrame = CFrame.new(G.pos(t) + UP * 1.2) * CFrame.Angles(0.6, 0, 0.4)
				end
			end)
			for j = 1, 3 do
				S.seq({ { (j - 1) * 0.45, function()
					if t.alive then
						G.knock(t, UP * 30)
						S.show("label", G.pos(t) + UP * (3 + j * 0.5), { tx = "AHI!", c = Color3.fromRGB(255, 90, 80), size = 0.5 })
					end
				end } })
			end
			chasers(me, t, rec, k, c)
		end)
		return true
	end

	return {
		onUnit = function(u, rec)
			-- solo la vespa capo (la prima) fa la mossa
			if #rec.units ~= 1 then
				return
			end
			u.special = {
				every = 8,
				range = 30,
				pause = 2.9,
				fn = function(me, t)
					return zigzag(me, t, rec)
				end,
			}
		end,
	}
end
