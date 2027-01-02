-- CANE FIUTABAGAGLI (stella P, summon): il cagnolino dal gran naso corre dai nemici come sempre. Ogni tanto si
-- ferma, naso a terra, e segue la pista a zig-zag lasciando impronte: "SNIFF... SNIFF...". Arrivato vicino al
-- nemico si pianta scodinzolando, "WOOF!": dalla sua tasca salta fuori un panino che resta sospeso sopra di lui
-- (il cerchio e' l'avviso), "UN PANINO!". Il cane fa un balzo per prenderlo e gli finisce addosso: "GNAM!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BREAD = Color3.fromRGB(235, 190, 120)
	local LEAF = Color3.fromRGB(110, 200, 80)
	local PAW = Color3.fromRGB(110, 80, 60)

	local function sniff(me, t, rec)
		if not (t and t.alive and me.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, BREAD)
		local start = me.pos
		local P = S.ground(G.pos(t))
		local d = G.flatDir(start, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, 1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local dist = math.max(0, (Vector3.new(P.X, 0, P.Z) - Vector3.new(start.X, 0, start.Z)).Magnitude - 4)
		local stop = start + d * dist
		S.hold(me, 2.4)
		S.say(me.model, "SNIFF... SNIFF...", Color3.new(1, 1, 1), 0.8)
		local prints = 0
		S.anim(0.85, function(a)
			if not me.alive then
				return
			end
			local zig = math.sin(a * math.pi * 4) * 1.6 * (1 - a)
			me.pos = S.ground(start:Lerp(stop, a) + side * zig)
			me.facing = d
			local want = math.floor(a * 5)
			while prints < want do
				prints = prints + 1
				S.part({ shape = "Cylinder", size = Vector3.new(0.08, 0.7, 0.7), color = PAW, cf = CFrame.new(S.ground(me.pos) + UP * 0.05 + side * ((prints % 2 == 0) and 0.4 or -0.4)) * CFrame.Angles(0, 0, math.pi / 2), life = 2.2 })
				S.show("smoke", me.pos + d * 1.2, { c = Color3.fromRGB(230, 230, 230), n = 1 })
			end
		end)
		local sandwich = {}
		S.seq({
			{ 0.85, function()
				if not (me.alive and t.alive) then
					return
				end
				S.say(me.model, "WOOF!", c, 0.5)
				S.show("label", P + UP * 6.5, { tx = "!", c = c, size = 1.2 })
				S.warn(P, 3.6, 1.1, c)
				sandwich[1] = S.part({ size = Vector3.new(1.8, 0.4, 1.4), color = BREAD, life = 1.4 })
				sandwich[2] = S.part({ size = Vector3.new(1.9, 0.15, 1.5), color = LEAF, life = 1.4 })
				sandwich[3] = S.part({ size = Vector3.new(1.8, 0.4, 1.4), color = BREAD, life = 1.4 })
				S.loop(function(dt, tt)
					if not sandwich[1].Parent or tt > 0.9 then
						return false
					end
					local h = math.min(1, tt * 4)
					local p = P + UP * (2 + 3 * h + math.sin(tt * 8) * 0.2)
					for i = 1, 3 do
						sandwich[i].CFrame = CFrame.new(p + UP * (i - 2) * 0.32) * CFrame.Angles(0, tt * 3, 0)
					end
					return me.alive
				end, 1)
				S.say(P + UP * 6, "UN PANINO!", c, 0.6)
				-- la coda scodinzola (i quadrupedi hanno il giunto Tail)
				for i = 0, 3 do
					G.after(i * 0.18, function()
						if me.model and me.model.Parent then
							S.pose(me.model, "Tail", CFrame.Angles(0, (i % 2 == 0) and 0.7 or -0.7, 0), 0.15)
						end
					end, "cane_fiutabagagli")
				end
			end },
			{ 1.7, function()
				if not me.alive then
					return
				end
				local from = me.pos
				S.anim(0.25, function(a)
					if me.alive then
						me.pos = S.ground(from:Lerp(P, a))
						me.hover = math.sin(a * math.pi) * 4
					end
				end, function()
					me.hover = 0
					if not me.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = "GNAM!", c = c, size = 1.3 })
					S.show("confetti", P + UP * 4, { c = Color3.fromRGB(255, 120, 160), c2 = BREAD, n = 10 })
					S.hit(me, P, 3.6, 8 * k, { knock = 14, up = 8, fx = item.fx, bag = rec })
					for i = 1, 3 do
						if sandwich[i] then
							S.remove(sandwich[i])
						end
					end
				end)
			end },
			{ 2.3, function()
				if me.model and me.model.Parent then
					S.pose(me.model, "Tail", CFrame.new(), 0.2)
				end
				S.release(me)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 30,
				pause = 2.4,
				fn = function(me, t)
					return sniff(me, t, rec)
				end,
			}
		end,
	}
end
