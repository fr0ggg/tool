-- FUCO (stella N, summon): il fuco fannullone attira i colpi dei nemici al posto tuo, come sempre. Ma lui
-- vuole solo dormire abbracciato al suo cuscino a righe: ogni tanto russa cosi' forte ("ronf... RONFFFF!", il cerchio
-- e' l'avviso) che l'onda del russare spinge via chi gli sta vicino. E se qualcuno lo picchia si sveglia
-- offeso, "CHI E' CHE DISTURBA?!", e gli tira il cuscino in testa (cerchio sul colpevole): "PAF!" di piume.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PILLOW = Color3.fromRGB(245, 245, 255)
	local STRIPE = Color3.fromRGB(120, 170, 255)

	local function snore(me, rec)
		if not (S.alive(rec) and me.alive and me.model) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(255, 210, 60))
		local P = S.ground(G.pos(me))
		S.hold(me, 1.4)
		S.say(me.model, "ronf... ronf...", c, 0.8)
		S.show("glyphs", me.model, { tx = "Zz", c = STRIPE, mode = "rise", n = 5 })
		S.warn(P, 14, 0.85, c)
		S.pose(me.model, "Head", CFrame.Angles(-0.4, 0, 0), 0.8)
		G.after(0.85, function()
			if not (S.alive(rec) and me.alive) then
				return
			end
			if me.model then
				S.pose(me.model, "Head", CFrame.Angles(0.3, 0, 0), 0.1)
			end
			S.show("label", P + UP * 7, { tx = "RONFFFF!", c = c, size = 1.4 })
			S.show("ring", P + UP, { c = STRIPE, r = 14, n = 3 })
			S.fx("force", { c = STRIPE, mode = "repel", pos = P, r = 14, time = 0.4 })
			S.hit(me, P, 14, 6 * k, { knock = 40, up = 6, fx = item.fx, bag = rec })
		end, "fuco")
		return true
	end

	local function pillow(me, src, rec)
		if rec.pillowAt and G.now() - rec.pillowAt < 2.5 then
			return
		end
		if not (S.alive(rec) and me.alive and me.model and src and src.alive and src.team ~= me.team) then
			return
		end
		rec.pillowAt = G.now()
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, STRIPE)
		local P = S.ground(G.pos(src))
		local from = G.pos(me) + UP * 2
		local hug = me.fucoPillow
		if hug then
			hug[1].Transparency = 1
			hug[2].Transparency = 1
			G.after(1.6, function()
				hug[1].Transparency = 0
				hug[2].Transparency = 0
			end, "fuco")
		end
		S.say(me.model, "CHI E' CHE DISTURBA?!", Color3.fromRGB(255, 120, 90), 0.8)
		S.warn(P, 3.5, 0.75, c)
		local pl = S.part({ size = Vector3.new(2.4, 1, 1.6), color = PILLOW, mat = "Fabric", life = 1.2 })
		local band = S.part({ size = Vector3.new(0.5, 1.05, 1.65), color = STRIPE, mat = "Fabric", life = 1.2 })
		S.loop(function()
			if not pl.Parent then
				return false
			end
			band.CFrame = pl.CFrame
			return true
		end, 1.2)
		S.fly(pl, from, P + UP * 2, 0.75, 5, function()
			if not (S.alive(rec) and me.alive) then
				return
			end
			S.show("label", P + UP * 6, { tx = "PAF!", c = STRIPE, size = 1.2 })
			S.show("props", P + UP * 2, { c = PILLOW, n = 10, mode = "ball" })
			S.hit(me, P, 3.5, 7 * k, { knock = 18, stun = 0.4, fx = item.fx, bag = rec })
			S.fade(pl, 0.2)
			S.fade(band, 0.2)
		end, 1.5)
	end

	return {
		onUnit = function(u, rec)
			S.say(u.model, "NON SI LAVORA...", STRIPE, 1)
			-- il cuscino a righe che si porta dietro
			local hug = S.part({ size = Vector3.new(1.8, 0.8, 1.2), color = PILLOW, mat = "Fabric", life = 16 })
			local hugB = S.part({ size = Vector3.new(0.4, 0.85, 1.25), color = STRIPE, mat = "Fabric", life = 16 })
			u.fucoPillow = { hug, hugB }
			S.loop(function(dt, t)
				if not (u.alive and u.model and u.model.Parent and hug.Parent) then
					S.remove(hug)
					S.remove(hugB)
					return false
				end
				local cf = S.cf(u.model) * CFrame.new(0, -0.3, -1.2) * CFrame.Angles(0, 0, math.sin(t * 2) * 0.15)
				hug.CFrame = cf
				hugB.CFrame = cf
				return true
			end, 16)
			S.onHurt(u, function(amount, src)
				pillow(u, src, rec)
			end, 15)
			u.special = {
				every = 5,
				range = 22,
				pause = 1.2,
				next = G.now() + 0.6,
				fn = function(me)
					return snore(me, rec)
				end,
			}
		end,
	}
end
