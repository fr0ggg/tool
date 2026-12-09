-- PIGIAMA A REAZIONE (stella M, move): il volo coi razzi del pigiama resta. Ma sei ancora mezzo
-- addormentato e ti metti a contare le pecore: "UNA PECORA..." e dal pigiama salta giu' una pecorella di
-- lana che vola ad arco e atterra sul nemico, "BEEE!" (il cerchio dice dove cade). "DUE PECORE...", ne
-- arriva un'altra. "TRE... ZZZ": la terza e' una pecorona enorme che gli piomba addosso e lo fa
-- addormentare. Tu sbadigli: "UAAAH... CHE SONNO".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOL = Color3.fromRGB(250, 250, 245)
	local FACE = Color3.fromRGB(45, 40, 45)
	local SKY = Color3.fromRGB(150, 200, 255)
	local PUFF = {
		Vector3.new(0, 0.55, 0), Vector3.new(0.6, 0.2, 0.3), Vector3.new(-0.6, 0.2, -0.3),
	}

	local function sheep(u, item, bag, i, cW)
		local e = S.enemy(u, 55)
		if not (e and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local big = i == 3
		local z = big and 2.2 or 1
		local c = G.fxColor(item.fx, item.colors[1] or SKY)
		local P = S.ground(G.pos(e))
		local r = big and 5 or 3.5
		local parts = {}
		local body = S.part({ shape = "Ball", size = Vector3.new(2.2, 1.8, 2.6) * z, color = cW, mat = "Fabric", life = 2 })
		for j = 1, #PUFF do
			parts[j] = { S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2) * z, color = cW, mat = "Fabric", life = 2 }), PUFF[j] * z }
		end
		parts[#parts + 1] = { S.part({ shape = "Ball", size = Vector3.new(0.9, 1, 1.1) * z, color = FACE, life = 2 }), Vector3.new(0, 0.4, -1.4) * z }
		for s = -1, 1, 2 do
			parts[#parts + 1] = { S.part({ size = Vector3.new(0.3, 1, 0.3) * z, color = FACE, life = 2 }), Vector3.new(s * 0.6, -1, -0.5) * z }
		end
		local from = u.root.Position + UP * 1.5
		local names = { "UNA PECORA...", "DUE PECORE...", "TRE... ZZZ" }
		S.say(u.model, names[i], SKY, 0.7)
		S.warn(P, r, 0.8, c)
		local d = G.flatDir(from, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		S.anim(0.8, function(a)
			if not body.Parent then
				return
			end
			local p = from:Lerp(P + UP * 1.2 * z, a) + UP * 8 * a * (1 - a)
			local cf = S.face(p, d) * CFrame.Angles(0, 0, math.sin(a * 18) * 0.3)
			body.CFrame = cf
			for j = 1, #parts do
				local kick = (j > #PUFF + 1) and CFrame.Angles(math.sin(a * 30) * 0.6, 0, 0) or CFrame.new()
				parts[j][1].CFrame = cf * CFrame.new(parts[j][2]) * kick
			end
		end, function()
			if u.alive then
				S.show("label", P + UP * (4 + z * 2), { tx = big and "BEEEEEE!!" or "BEEE!", c = cW, size = big and 1.4 or 0.9 })
				S.show("props", P + UP, { c = cW, n = big and 10 or 5, mode = "ball" })
				local _, list = S.hit(u, P, r, (big and 8 or 4) * k, { knock = big and 14 or 8, up = big and 4 or 0, fx = item.fx, bag = bag })
				if big then
					for m = 1, #list do
						S.status(list[m].u, "sleep", 1)
						S.show("glyphs", list[m].u.model, { tx = "Z", c = SKY, n = 5 })
					end
				end
			end
			S.fade(body, 0.35)
			for j = 1, #parts do
				S.fade(parts[j][1], 0.35)
			end
		end)
	end

	local function count(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local bag = { item = item }
		local cW = WOOL
		S.say(u.model, "ZZZ... MMH?", SKY, 0.5)
		for i = 1, 3 do
			G.after(0.2 + (i - 1) * 0.85, function()
				sheep(u, item, bag, i, cW)
			end, "pigiama pecora")
		end
		G.after(3.1, function()
			if u.alive then
				S.say(u.model, "UAAAH... CHE SONNO", SKY, 0.8)
			end
		end, "pigiama sbadiglio")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				count(ps, item)
			end, "pigiama a reazione")
		end,
	}
end
