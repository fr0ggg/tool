-- LETTO (stella C): un letto cade davanti a te e tu ci salti sopra. Mentre rimbalzi (e recuperi
-- vita col pisolino) ogni rimbalzo spara un cuscino sul nemico piu' vicino, con l'avviso dove
-- cade e le piume che volano. Al terzo rimbalzo il letto ti lancia in alto, poi fa una capriola
-- in aria e piomba a materasso in giu' sul nemico: "MATERASSO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DREAM = Color3.fromRGB(170, 200, 255)

	local function run(rec, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.7, 2)
		local H = 2.5 * sz
		local cPil = item.colors[1] or Color3.fromRGB(250, 250, 255)
		local c = G.fxColor(item.fx, DREAM)
		local P = S.ground(G.pos(u) + dir * 6)
		local bed = S.model(item, { height = H })
		rec.model = rec.model or bed
		rec.bits = {}
		S.warn(P, 3, 0.5, c)
		S.place(bed, S.face(P + UP * 20, dir))
		S.fly(bed, P + UP * 20, P, 0.5, 0, function()
			S.fx("thud", { pos = P, r = 4 })
			S.show("glyphs", P + UP * H, { tx = "ZZZ", c = DREAM, n = 6 })
		end)
		-- tre cuscini sopra il letto
		local pillows = {}
		for i = 1, 3 do
			pillows[i] = S.part({ size = Vector3.new(1.6, 0.6, 1) * sz, color = i == 2 and (item.colors[2] or cPil) or cPil, life = 9 })
			rec.bits[#rec.bits + 1] = pillows[i]
		end
		local function stack()
			for i = 1, 3 do
				local p = pillows[i]
				if p and p.Parent and not p:GetAttribute("Via") and bed.Parent then
					p.CFrame = S.cf(bed) * CFrame.new((i - 2) * 1.7 * sz, H + 0.4 * sz, -H * 0.6) * CFrame.Angles(0, (i - 2) * 0.3, 0)
				end
			end
		end
		S.loop(function()
			stack()
			return S.alive(rec) and bed.Parent ~= nil
		end, 9)

		S.seq({
			{ 0.6, function()
				if not (S.alive(rec) and u.alive and bed.Parent) then
					return
				end
				S.say(bed, "UN PISOLINO... E VIA!", DREAM, 1.2)
				G.buff(u, "regen", (item.p and item.p.amt) or 10, 5)
				S.ride(u, bed, 2.35)
			end },
		})
		-- tre rimbalzi: ad ogni rimbalzo vola un cuscino
		for i = 1, 3 do
			S.seq({
				{ 0.8 + (i - 1) * 0.65, function()
					if not (S.alive(rec) and bed.Parent) then
						return
					end
					local base = S.cf(bed)
					S.anim(0.6, function(a)
						if bed.Parent then
							S.place(bed, base + UP * (1.6 * i * 4 * a * (1 - a)))
						end
					end, function()
						if bed.Parent then
							S.place(bed, base)
							S.fx("pulse", { pos = P, r = 3, c = DREAM })
						end
					end)
					S.show("label", P + UP * (H + 3), { tx = i == 3 and "BOING!!!" or "BOING!", c = DREAM })
					local p = pillows[i]
					local e = u.alive and S.enemy(u, 40)
					if not (p and p.Parent and e) then
						return
					end
					p:SetAttribute("Via", true)
					local land = S.ground(G.pos(e))
					S.warn(land, 3, 0.6, cPil)
					S.fly(p, p.Position, land + UP * 0.5, 0.6, 6, function()
						if not S.alive(rec) then
							return
						end
						S.hit(u, land + UP, 3, 4 * k, { fx = item.fx, knock = 18, slow = 1.2, bag = rec })
						S.show("props", land + UP, { c = cPil, n = 8, mode = "ball", size = 0.3 })
						S.show("label", land + UP * 3, { tx = "PUF!", c = cPil })
						S.fade(p, 0.3)
					end, 2)
				end },
			})
		end
		-- il letto ti lancia in alto e poi piomba sul nemico a materasso in giu'
		S.seq({
			{ 3.0, function()
				if not (S.alive(rec) and bed.Parent) then
					return
				end
				if u.alive then
					S.unride(u)
					G.motion(u, "impulse", UP * 55)
					S.say(G.pos(u) + UP * 2, "SUPER SALTO!", DREAM, 1)
				end
				local e = u.alive and S.enemy(u, 40)
				local land = e and S.ground(G.pos(e)) or S.ground(P + dir * 12)
				S.warn(land, 4.5, 0.9, c)
				S.say(bed, "MATERASSO!", c, 1)
				local from = S.cf(bed).Position
				local face = G.flatDir(from, land)
				S.anim(0.9, function(a)
					if bed.Parent then
						local pos = from:Lerp(land, a) + UP * (12 * 4 * a * (1 - a)) + UP * (H * a)
						S.place(bed, S.face(pos, face) * CFrame.Angles(0, 0, math.pi * S.ease.inOut(a)))
					end
				end, function()
					if not (S.alive(rec) and bed.Parent) then
						return
					end
					S.fx("quake", { pos = land, r = 6 })
					S.show("props", land + UP, { c = cPil, n = 12, mode = "cube", size = 0.25 })
					S.boom(u, land + UP, 4.5, 12 * k, { fx = item.fx, knock = 40, stun = 0.8, c = c, bag = rec })
					S.show("glyphs", land + UP * 2, { tx = "ZZZ", c = DREAM, n = 5 })
					S.seq({ { 0.8, function()
						if bed.Parent then
							S.fade(bed, 0.5)
						end
					end } })
				end)
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 5.5
			rec.expires = G.now() + 5.5
			local u = S.owner(rec)
			dir = dir and Vector3.new(dir.X, 0, dir.Z) or S.dir(u)
			if dir.Magnitude < 0.01 then
				dir = S.dir(u)
			end
			run(rec, dir.Unit)
		end,
		onEnd = function(rec)
			for _, p in ipairs(rec.bits or {}) do
				S.remove(p)
			end
			if rec.model and rec.model.Parent then
				S.fade(rec.model, 0.3)
			end
			local u = S.owner(rec)
			if u then
				S.unride(u)
			end
		end,
	}
end
