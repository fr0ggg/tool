-- KO (stella E, arma): al posto del pugno secco carichi il colpo. Il guantone si tira indietro
-- tremando e si gonfia, sopra di te un fumetto scrive "K..." e poi "K... K..." mentre si riempie la
-- barra; a terra il cerchio rosso dove arrivera' (l'avviso). A carica piena il pugno parte: "K.O.!",
-- il nemico vola indietro con le stelline in testa. Dove ricade sale da terra un ring con quattro pali
-- e le corde: "DING DING!" e chi ci resta dentro e' stordito.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(220, 30, 40)
	local GOLD = Color3.fromRGB(255, 215, 70)
	local ROPE = Color3.fromRGB(245, 245, 245)

	local function ring(u, item, w, at, k)
		local parts = {}
		for i = 1, 4 do
			local a = math.rad(45 + i * 90)
			local p = at + Vector3.new(math.cos(a), 0, math.sin(a)) * 4.2
			parts[#parts + 1] = { S.part({ shape = "Cylinder", size = Vector3.new(3, 0.5, 0.5), color = (i % 2 == 0) and RED or Color3.fromRGB(40, 80, 220), life = 2.2 }), p, true }
		end
		for i = 1, 4 do
			local a = math.rad(45 + i * 90)
			local b = math.rad(45 + (i % 4 + 1) * 90)
			local p1 = at + Vector3.new(math.cos(a), 0, math.sin(a)) * 4.2
			local p2 = at + Vector3.new(math.cos(b), 0, math.sin(b)) * 4.2
			parts[#parts + 1] = { S.part({ size = Vector3.new(0.18, 0.18, (p2 - p1).Magnitude), color = ROPE, life = 2.2 }), (p1 + p2) / 2, false, p2 - p1 }
		end
		S.warn(at, 4, 0.55, GOLD)
		S.anim(0.55, function(a)
			local y = -3 + S.ease.back(a) * 3
			for i = 1, #parts do
				local q = parts[i]
				if q[1].Parent then
					if q[3] then
						q[1].CFrame = CFrame.new(q[2] + UP * (1.5 + y)) * CFrame.Angles(0, 0, math.pi / 2)
					else
						q[1].CFrame = CFrame.lookAt(q[2] + UP * (2.4 + y), q[2] + UP * (2.4 + y) + q[4])
					end
				end
			end
		end, function()
			if not u.alive then
				return
			end
			S.show("label", at + UP * 5, { tx = "DING DING!", c = GOLD, size = 1.3 })
			S.show("ring", at + UP * 2.4, { c = GOLD, r = 4 })
			S.hit(u, at, 4, 3 * k, { knock = 0, stun = 1, fx = item.fx, bag = w })
			for i = 1, #parts do
				S.fade(parts[i][1], 0.5)
			end
		end)
	end

	local function charge(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = item.colors[1] or RED
		local dir = S.dir(u, ps.aim)
		local e = G.nearestEnemy(u.team, G.pos(u) + dir * 8, 10)
		local at = S.ground(e and G.pos(e) or (G.pos(u) + dir * 6))
		dir = G.flatDir(G.pos(u), at)
		item.ready = math.max(item.ready or 0, G.now() + 1.6)
		local glove = S.prop("glove", "boxing", { c, item.colors[2] or ROPE }, 1.4)
		S.remove(glove, 1.6)
		S.say(u.model, "K...", c, 0.45)
		S.show("meter", u, { tx = "K.O.", c = c, dur = 0.9 })
		S.warn(at, 3.5, 0.9, c)
		G.after(0.45, function()
			if u.alive then
				S.say(u.model, "K... K...", c, 0.45)
			end
		end, "ko fumetto")
		S.anim(1.05, function(a)
			if not (u.alive and u.root and glove.Parent) then
				return
			end
			local base = G.pos(u) + UP * 1.2 + Vector3.new(-dir.Z, 0, dir.X) * 1.4
			local p
			if a < 0.86 then
				local b = a / 0.86
				p = base - dir * (1.5 * b) + Vector3.new(math.random() - 0.5, math.random() - 0.5, 0) * 0.3 * b
				pcall(function()
					glove:ScaleTo(1 + b * 0.7)
				end)
			else
				p = base:Lerp(at + UP * 2.5, (a - 0.86) / 0.14)
			end
			S.place(glove, S.face(p, dir))
		end, function()
			S.fade(glove, 0.3)
			if not u.alive then
				return
			end
			S.show("label", at + UP * 4.5, { tx = "K.O.!", c = c, size = 1.5 })
			S.flash(at, ROPE, 6)
			local _, list = S.hit(u, at, 3.5, 10 * k, { knock = 75, up = 25, fx = item.fx, bag = w })
			local t = list[1] and list[1].u
			if t then
				S.show("glyphs", t, { tx = "*", c = GOLD, n = 5, mode = "orbit", dur = 1.6 })
				G.after(0.7, function()
					if t.alive and u.alive then
						ring(u, item, w, S.ground(G.pos(t)), k)
					end
				end, "ko ring")
			end
		end)
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			return charge(ps, item, w)
		end,
	}
end
