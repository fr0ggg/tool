-- SPUTO (stella G, arma): gli sputacchi a raffica restano. Al primo colpo e poi ogni quinto guardi in su
-- e "PFFFT!": sputi dritto verso il cielo. La goccia sale, si gonfia lassu' tremolando e si divide in
-- tre. Sotto il nemico si accende il cerchio celeste (l'avviso) e la pioggia di saliva gli casca in testa:
-- "SPLASH!", e resta incollato in una pozzanghera appiccicosa. Chi sputa in su... ma stavolta tocca a lui!
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SPIT = Color3.fromRGB(170, 225, 255)
	local FOAM = Color3.fromRGB(245, 250, 255)

	local function skyward(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or SPIT)
		local sz = math.clamp(item.size or 1, 0.8, 1.6)
		item.ready = math.max(item.ready or 0, G.now() + 1.5)
		local mouth = G.pos(u) + UP * 2
		S.say(u.model, "PFFFT!", c, 0.6)
		local blob = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1) * sz, color = c, mat = "Glass", transp = 0.25, life = 2, pos = mouth })
		local top = mouth + UP * 26
		S.fly(blob, mouth, top, 0.45, 0)
		G.after(0.45, function()
			if not (u.alive and blob.Parent) then
				S.remove(blob)
				return
			end
			-- lassu' si gonfia e trema
			S.anim(0.3, function(a)
				if blob.Parent then
					blob.Size = Vector3.new(1, 1, 1) * sz * (1 + a * 1.6)
					blob.CFrame = CFrame.new(top + Vector3.new(math.sin(a * 50) * 0.4, 0, 0))
				end
			end)
			local e = S.enemy(u, 45)
			local P = e and S.ground(G.pos(e)) or S.ground(G.pos(u) + S.dir(u, ps.aim) * 14)
			local R = 3.5 * sz
			S.warn(P, R, 0.75, c)
			S.say(P + UP * 6, "GOCCIA IN ARRIVO...", FOAM, 0.6)
			G.after(0.3, function()
				S.remove(blob)
				if not u.alive then
					return
				end
				S.show("label", top, { tx = "PLOP!", c = c, size = 0.7 })
				for i = 1, 3 do
					local ang = i * 2.1
					local land = P + Vector3.new(math.cos(ang), 0, math.sin(ang)) * (i == 1 and 0 or 1.4)
					local drop = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4) * sz, color = c, mat = "Glass", transp = 0.2, life = 1, pos = top })
					S.fly(drop, top + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 1.5, land + UP * 0.5, 0.45 + i * 0.03, 0)
				end
			end, "sputo")
			G.after(0.78, function()
				if not (u.alive and w.item == item) then
					return
				end
				S.show("label", P + UP * 4, { tx = "SPLASH!", c = c, size = 1.2 })
				S.fx("geyser", { c = c, pos = P, r = R * 0.6 })
				S.show("props", P + UP, { mode = "ball", c = FOAM, n = 8, size = 0.35 })
				local _, list = S.hit(u, P, R, 9 * k, { knock = 5, slow = 2, fx = item.fx, bag = w })
				for i = 1, #list do
					S.status(list[i].u, "glue", 1.2, 1, u)
				end
				local pud = S.part({ shape = "Cylinder", size = Vector3.new(0.12, R * 2, R * 2), color = c, mat = "Glass", transp = 0.35, cf = CFrame.new(P + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2), life = 3 })
				G.after(2.4, function()
					if pud.Parent then
						S.fade(pud, 0.5)
					end
				end, "sputo")
			end, "sputo")
		end, "sputo")
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 5 ~= 1 then
				return false
			end
			return skyward(ps, item, w)
		end,
	}
end
