-- ROBOT FRIGORIFERO (stella R, summon): il frigo che ti corre addosso e ti congela resta. Ogni tanto pero'
-- gli scappano le CALAMITE: la fragolina, il limone, la stellina e la lettera B volano via dallo sportello
-- e si appiccicano al nemico, "TAC TAC TAC!" (il cerchio e' l'avviso). Il frigo spalanca la porta con la
-- lucina accesa, "TORNATE A CASA!", e le calamite rientrano di corsa tirandosi dietro il nemico. Poi
-- "SBAM!": la porta si chiude e lo sbuffo gelato lo congela. "LA LUCE SI SPEGNE DAVVERO!"
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ICE = Color3.fromRGB(170, 230, 255)
	local MAGS = {
		{ "Ball", Color3.fromRGB(235, 60, 70) },
		{ "Ball", Color3.fromRGB(255, 230, 60) },
		{ "Wedge", Color3.fromRGB(90, 210, 110) },
		{ "Block", Color3.fromRGB(70, 130, 240) },
	}

	local function magnets(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cW = item.colors[1] or Color3.fromRGB(245, 245, 250)
		local c = G.fxColor(item.fx, ICE)
		S.hold(me, 3.2)
		local h = S.height(model)
		local rad = math.clamp(me.radius or 1.5, 1, 3)
		local L = 3.3
		local door = S.lid(model, { size = Vector3.new(rad * 1.8, h * 0.85, 0.3), pos = Vector3.new(0, h * 0.5, -rad - 0.2), hinge = Vector3.new(rad * 0.9, 0, 0), axis = "y", color = cW })
		S.remove(door.part, L)
		local lamp = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = Color3.fromRGB(255, 250, 200), neon = true, transp = 1, life = L })
		local mags = {}
		for i = 1, 4 do
			mags[i] = S.part({ shape = MAGS[i][1], size = Vector3.new(0.8, 0.8, 0.8), color = MAGS[i][2], life = L })
		end
		local P = S.ground(G.pos(t))
		local d = G.flatDir(me.pos, P)
		if d.Magnitude > 0.01 then
			me.facing = d
		else
			d = me.facing or Vector3.new(0, 0, -1)
		end
		local front = me.pos + d * (rad + 0.4) + UP * (h * 0.5)
		S.say(model, "EHI! LE MIE CALAMITE!", c, 0.7)
		S.warn(P, 3.5, 0.75, c)
		for i = 1, 4 do
			local from = front + Vector3.new(-d.Z, 0, d.X) * ((i - 2.5) * 0.7)
			mags[i].CFrame = CFrame.new(from)
			S.fly(mags[i], from, P + UP * (1.5 + i * 0.6), 0.55 + i * 0.05, 3, nil, 1)
		end
		local seen = { pulled = false }
		S.seq({
			{ 0.8, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", P + UP * 6, { tx = "TAC TAC TAC!", c = c, size = 0.9 })
				S.hit(me, P, 3.5, 3 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = rec })
			end },
			{ 1.0, function()
				if not (me.alive and model.Parent) then
					return
				end
				door:open(0.35, 110)
				lamp.Transparency = 0
				lamp.CFrame = CFrame.new(me.pos + d * (rad * 0.3) + UP * (h * 0.8))
				S.say(model, "TORNATE A CASA!", cW, 0.7)
				local len = math.max(2, (P - me.pos).Magnitude)
				S.part({ size = Vector3.new(4, 0.1, len), color = c, neon = true, transp = 0.6, life = 1.1, cf = CFrame.lookAt((me.pos + P) / 2 + UP * 0.06, P + UP * 0.06) })
			end },
			{ 1.4, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				local home = me.pos + d * (rad + 0.4) + UP * (h * 0.5)
				for i = 1, 4 do
					if mags[i].Parent then
						S.fly(mags[i], mags[i].Position, home, 0.4, 1, function()
							S.fade(mags[i], 0.2)
						end)
					end
				end
				local list = S.targets(me.team, P, 4)
				for i = 1, #list do
					local e = list[i].u
					if e.alive and not seen[e] then
						seen[e] = true
						G.knock(e, G.flatDir(G.pos(e), me.pos) * 45 + UP * 8)
						S.show("label", G.pos(e) + UP * 4, { tx = "ZIIP!", c = c, size = 0.8 })
					end
				end
			end },
			{ 1.9, function()
				if not (me.alive and S.alive(rec) and model.Parent) then
					return
				end
				door:close(0.15)
				local tp = t.alive and G.pos(t) or P
				local range = math.clamp((tp - me.pos).Magnitude + 5, 8, 28)
				S.show("label", me.pos + UP * (h + 3), { tx = "SBAM!", c = cW, size = 1.3 })
				S.fx("cone", { c = c, dir = d, from = me.pos + UP * 2, range = range })
				S.cone(me, me.pos, d, range, 45, 7 * k, { knock = 20, freeze = 1.2, fx = item.fx, bag = rec })
				S.show("smoke", me.pos + d * (rad + 1) + UP, { c = ICE, n = 6, r = 2 })
			end },
			{ 2.4, function()
				lamp.Transparency = 1
				S.say(model, "...LA LUCE SI SPEGNE DAVVERO!", c, 0.8)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 26,
				pause = 3.2,
				fn = function(me, t)
					return magnets(me, t, rec)
				end,
			}
		end,
	}
end
