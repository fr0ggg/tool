-- TRAM (stella H, cavalcatura): corre e fulmina come sempre. Ogni tanto inchioda, "DLIN DLIN! FERMATA!",
-- e alza l'asta sul tetto che sprizza scintille. Sopra il nemico scende una gigantesca obliteratrice gialla
-- con la lucina verde, e sotto di lui si accende il cerchio: "OBLITERARE IL BIGLIETTO!". Poi "TAC!" la
-- macchinetta lo timbra schiacciandolo, e dall'asta del tram parte una scarica: "BIGLIETTO TIMBRATO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YEL = Color3.fromRGB(255, 205, 40)
	local GREEN = Color3.fromRGB(60, 230, 90)
	local DARK = Color3.fromRGB(40, 40, 45)

	local function stamp(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, Color3.fromRGB(120, 200, 255))
		local band = item.colors[1] or Color3.fromRGB(255, 130, 30)
		S.hold(me, 2.4)
		S.say(model, "DLIN DLIN! FERMATA!", band, 0.9)
		-- l'asta del pantografo che si alza sul tetto
		local h = S.height(model)
		local pole = S.part({ size = Vector3.new(0.25, 4, 0.25), color = DARK, mat = "Metal", life = 2.5 })
		local up = 0
		S.loop(function(dt, tt)
			if not (pole.Parent and model.Parent) then
				return false
			end
			pole.CFrame = S.cf(model) * CFrame.new(0, h, 0) * CFrame.Angles(math.rad(70 - 50 * up), 0, 0) * CFrame.new(0, 2, 0)
			return tt < 2.4
		end, 2.5)
		S.anim(0.3, function(a)
			up = a
		end)
		local function tip()
			return pole.CFrame * Vector3.new(0, 2, 0)
		end
		S.show("sparkle", tip(), { c = c, n = 8 })
		local P = S.ground(G.pos(t))
		local box = S.part({ size = Vector3.new(3, 3.6, 2.2), color = YEL, life = 2.4 })
		local slot = S.part({ size = Vector3.new(2, 0.3, 2.3), color = DARK, life = 2.4 })
		local light = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = GREEN, neon = true, life = 2.4 })
		local y = 14
		local face = G.flatDir(P, me.pos)
		S.loop(function(dt, tt)
			if not box.Parent then
				return false
			end
			local cf = CFrame.lookAt(P + UP * y, P + UP * y + face)
			box.CFrame = cf
			slot.CFrame = cf * CFrame.new(0, -0.6, 0)
			light.CFrame = cf * CFrame.new(0.8, 1.1, -1.15)
			light.Transparency = (math.floor(tt * 6) % 2 == 0) and 0 or 0.7
			return tt < 2.3
		end, 2.4)
		S.seq({
			{ 0.2, function()
				if t.alive then
					P = S.ground(G.pos(t))
				end
				S.warn(P, 3.5, 1.0, YEL)
				S.anim(0.4, function(a)
					y = 14 - 7 * S.ease.out(a)
				end)
				S.say(P + UP * 10, "OBLITERARE IL BIGLIETTO!", YEL, 0.9)
			end },
			{ 1.1, function()
				S.anim(0.1, function(a)
					y = 7 - 5.2 * a
				end)
			end },
			{ 1.2, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", P + UP * 6, { tx = "TAC!", c = YEL, size = 1.1 })
				S.fx("thud", { pos = P, r = 3.5 })
				local _, list = S.hit(me, P, 3.5, 8 * k, { stun = 0.8, knock = 4, fx = item.fx, bag = rec })
				for j = 1, #(list or {}) do
					S.show("glyphs", list[j].u, { tx = "#", c = YEL, mode = "burst", dur = 0.6 })
				end
				S.warn(P, 2.5, 0.6, c)
			end },
			{ 1.45, function()
				S.anim(0.3, function(a)
					y = 1.8 + 5 * S.ease.out(a)
				end)
			end },
			{ 1.8, function()
				if not (me.alive and S.alive(rec) and pole.Parent) then
					return
				end
				S.fx("bolt", { from = tip(), to = P + UP * 2, c = c })
				S.show("label", P + UP * 7, { tx = "BIGLIETTO TIMBRATO!", c = c, size = 0.8 })
				S.hit(me, P, 2.5, 4 * k, { knock = 18, up = 6, fx = item.fx, bag = rec })
			end },
			{ 2.0, function()
				S.fade(box, 0.3)
				S.fade(slot, 0.3)
				S.fade(light, 0.3)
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
				next = G.now() + 0.5,
				fn = function(me, t)
					return stamp(me, t, rec)
				end,
			}
		end,
	}
end
