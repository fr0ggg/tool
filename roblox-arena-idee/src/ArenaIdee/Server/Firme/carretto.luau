-- CARRETTO (stella S, mount): carichi gli amici sul carretto e giu' a tutta velocita', come sempre. Ogni tanto
-- pero' il carretto si ferma davanti a un nemico con tre balle di fieno in fila sul pianale, "CARICO PRONTO!"...
-- e sotto le ruote spuntano dei DOSSI di legno: "TUM-TUM!". A ogni sobbalzo una balla salta giu' dal carico e
-- vola ad arco verso il nemico (ogni balla ha il suo cerchio dove atterra), "OPLA'!": la prima a sinistra, la
-- seconda a destra, e la terza, la piu' grossa, gli atterra proprio davanti e scoppia in una nuvola di paglia
-- che lo butta all'indietro. Il carretto riparte scuotendo il pianale vuoto: "CHE STRADA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local HAY = Color3.fromRGB(225, 190, 90)
	local TWINE = Color3.fromRGB(190, 50, 40)
	local BUMP = Color3.fromRGB(130, 90, 50)

	local function unload(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, HAY)
		S.hold(me, 2.9)
		local h = S.height(model)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(me.pos, P)
		if d.Magnitude < 0.1 then
			d = S.cf(model).LookVector
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3
		local bales = {}
		for i = 1, 3 do
			local s = (i == 3) and 1.4 or 1
			local p = S.part({ size = Vector3.new(1.6 * s, 1.2 * s, 2.2 * s), color = HAY, mat = "Grass", life = L })
			local band = S.part({ size = Vector3.new(1.65 * s, 1.25 * s, 0.15), color = TWINE, life = L })
			bales[i] = { p = p, band = band, s = s, flying = false }
		end
		local st = { jolt = 0 }
		S.loop(function(dt, tt)
			if not (model.Parent and bales[1].p.Parent) then
				return false
			end
			local base = S.cf(model)
			for i = 1, 3 do
				local b = bales[i]
				if not b.flying then
					local cf = base * CFrame.new((i - 2) * 1.7, h * 0.75 + st.jolt + b.s * 0.6, 0.5)
					b.p.CFrame = cf
				end
				b.band.CFrame = b.p.CFrame
			end
			return true
		end, L)
		S.say(model, "CARICO PRONTO!", HAY, 0.6)
		local spots = { P - side * 2.6, P + side * 2.6, P - d * 1.2 }
		local dmg = { 4, 4, 9 }
		for i = 1, 3 do
			local t0 = 0.45 + (i - 1) * 0.6
			G.after(t0, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				local Ti = S.ground(spots[i])
				local r = (i == 3) and 4.5 or 3
				S.warn(Ti, r, 0.65, c)
				G.after(0.2, function()
					if not (me.alive and S.alive(rec) and bales[i].p.Parent) then
						return
					end
					local bump = S.part({ size = Vector3.new(h * 0.9, 0.6, 1), color = BUMP, mat = "Wood", life = 0.6 })
					bump.CFrame = S.face(me.pos + d * (h * 0.3), d) * CFrame.new(0, 0.3, 0)
					S.show("label", me.pos + UP * (h + 2), { tx = "TUM-TUM!", c = BUMP, size = 0.9 })
					S.fx("thud", { pos = me.pos, r = h * 0.6 })
					S.anim(0.3, function(a)
						st.jolt = math.sin(a * math.pi) * 1.2
					end)
					local b = bales[i]
					b.flying = true
					S.fly(b.p, b.p.Position, Ti + UP * (0.6 * b.s), 0.45, 6, function()
						if not (me.alive and S.alive(rec)) then
							return
						end
						S.show("label", Ti + UP * 4, { tx = (i == 3) and "SBOFF!" or "OPLA'!", c = HAY, size = (i == 3) and 1.3 or 0.9 })
						S.fx("poof", { c = HAY, pos = Ti + UP, r = r })
						if i == 3 then
							S.show("confetti", Ti + UP * 2, { c = HAY, c2 = TWINE, n = 18, r = 5 })
							S.fade(b.p, 0.15)
							S.fade(b.band, 0.15)
						end
						S.hit(me, Ti, r, dmg[i] * k, { knock = (i == 3) and 32 or 12, up = (i == 3) and 18 or 8, fx = item.fx, bag = rec })
					end, 1)
				end, "carretto balla")
			end, "carretto avviso")
		end
		G.after(2.6, function()
			if me.alive and model.Parent then
				S.say(model, "CHE STRADA!", TWINE, 0.6)
			end
			for i = 1, 3 do
				S.fade(bales[i].p, 0.3)
				S.fade(bales[i].band, 0.3)
			end
		end, "carretto fine")
		return true
	end

	return {
		onUnit = function(u, rec)
			if not u.model then
				return
			end
			u.special = { every = 7, range = 24, pause = 2.9, next = G.now() + 0.4, fn = function(me, t)
				return unload(me, t, rec)
			end }
		end,
	}
end
