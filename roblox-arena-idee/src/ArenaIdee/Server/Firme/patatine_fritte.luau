-- PATATINE FRITTE (stella C, arma): le fucilate normali restano. Al primo colpo e poi ogni quarto
-- "CROCK!": sopra la tua testa compare il cartoccio, si inclina all'indietro e spara in cielo sei
-- patatine dorate come frecce. Sul nemico si accendono sei cerchietti: le patatine ricadono di punta e
-- si piantano a terra. Subito dopo un gocciolone di ketchup cade dall'alto (cerchio rosso d'avviso):
-- "SPLAT!", pozza rossa appiccicosa che rallenta chi ci finisce dentro.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 205, 70)
	local RED = Color3.fromRGB(205, 25, 20)

	local function spotFor(u, ps, dir)
		local me = G.pos(u)
		local p = S.aim(u, ps.aim, 30)
		local flat = Vector3.new(p.X - me.X, 0, p.Z - me.Z)
		if flat.Magnitude < 8 then
			p = me + dir * 12
		elseif flat.Magnitude > 30 then
			p = me + flat.Unit * 30
		end
		return S.ground(p)
	end

	local function shower(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local gold = G.fxColor(item.fx, item.colors[1] or GOLD)
		local dir = S.dir(u, ps.aim)
		local target = spotFor(u, ps, dir)
		item.ready = math.max(item.ready or 0, G.now() + 1.8)

		-- il cartoccio sopra la testa che si inclina all'indietro
		local box = S.prop("food_long", "fries", { item.colors[1] or GOLD, item.colors[2] or RED }, 2.2)
		local head = G.pos(u) + UP * 4
		S.anim(0.4, function(a)
			if box.Parent and u.root then
				local p = u.root.Position + UP * (3.5 + a * 1.2)
				S.place(box, S.face(p, dir) * CFrame.Angles(math.rad(-50) * S.ease.back(a), 0, 0))
			end
		end)
		S.say(u.model, "CROCK!", gold, 0.8)

		-- sei punti d'arrivo attorno al nemico
		local spots = {}
		for i = 1, 6 do
			local ang = (i / 6) * math.pi * 2
			local r = (i % 2 == 0) and 3.5 or 1.5
			spots[i] = S.ground(target + Vector3.new(math.cos(ang) * r, 0, math.sin(ang) * r))
		end

		S.seq({
			{ 0.35, function()
				if not u.alive then
					return
				end
				for i = 1, 6 do
					S.warn(spots[i], 2.2, 0.9, gold)
					local fry = S.part({ size = Vector3.new(0.35, 0.35, 1.8), color = gold, mat = "SmoothPlastic", life = 3.2 })
					local from = (box.Parent and S.cf(box).Position or head) + UP
					local sky = spots[i] + UP * 28
					local spot = spots[i]
					-- su, dritte come frecce
					S.anim(0.45, function(a)
						if fry.Parent then
							local p = from:Lerp(sky, a)
							fry.CFrame = CFrame.lookAt(p, p + (sky - from).Unit)
						end
					end, function()
						-- giu' di punta, dopo l'avviso
						G.after(0.15 + i * 0.03, function()
							S.anim(0.28, function(a)
								if fry.Parent then
									local p = sky:Lerp(spot + UP * 0.6, a * a)
									fry.CFrame = CFrame.lookAt(p, p - UP)
								end
							end, function()
								if not fry.Parent then
									return
								end
								fry.CFrame = CFrame.lookAt(spot + UP * 0.6, spot + UP * 0.6 - UP + dir * 0.3)
								S.fx("pop", { pos = spot, r = 1.5, c = gold })
								if u.alive then
									S.hit(u, spot, 2.2, 3 * k, { knock = 8, fx = item.fx, bag = w })
								end
								S.fade(fry, 1.4)
							end)
						end, "patatine")
					end)
				end
			end },
			{ 0.9, function()
				if box.Parent then
					S.fade(box, 0.4)
				end
			end },
			{ 1.3, function()
				if not u.alive then
					return
				end
				-- il gocciolone di ketchup
				S.warn(target, 5, 0.75, RED)
				S.say(target + UP * 3, "KETCHUP IN ARRIVO!", RED, 0.9)
				local blob = S.part({ size = Vector3.new(2.6, 3.2, 2.6), shape = "Ball", color = RED, mat = "Glass", life = 2 })
				S.anim(0.75, function(a)
					if blob.Parent then
						blob.CFrame = CFrame.new(target + UP * (30 * (1 - a * a) + 1.5))
					end
				end, function()
					S.remove(blob)
					local puddle = S.part({ size = Vector3.new(0.2, 9, 9), shape = "Cylinder", color = RED, mat = "Glass",
						cf = CFrame.new(target + UP * 0.12) * CFrame.Angles(0, 0, math.pi / 2), life = 3 })
					S.show("label", target + UP * 3, { tx = "SPLAT!", c = RED })
					S.show("props", target, { mode = "ball", c = RED, n = 10, r = 6, size = 0.6 })
					S.shake(target, 1)
					if u.alive then
						S.hit(u, target, 5, 6 * k, { knock = 12, slow = 2, fx = item.fx, bag = w })
					end
					G.after(1.6, function()
						if puddle.Parent then
							S.fade(puddle, 1)
						end
					end, "patatine")
				end)
			end },
		})
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return false
			end
			return shower(ps, item, w)
		end,
	}
end
