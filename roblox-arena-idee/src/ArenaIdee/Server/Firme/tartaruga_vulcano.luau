-- TARTARUGA VULCANO (stella M, summon): lenta, durissima, sputa lava come sempre. Ogni tanto pero' il
-- vulcano sul guscio diventa un FORNO DA PASTICCERE: la tartaruga si ferma, "SFORNO!", il cratere
-- brontola e spara in alto un TORTINO AL CIOCCOLATO gigante che cade sul nemico (il cerchio e' l'avviso):
-- "PLOF!". Il tortino si spacca, "CUORE CALDO!", e il cioccolato fuso si allarga e scotta. Per finire una
-- spolverata di zucchero a velo: "PERFETTO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local Z90 = CFrame.Angles(0, 0, math.pi / 2)
	local ROCK = Color3.fromRGB(70, 60, 60)
	local LAVA = Color3.fromRGB(255, 110, 30)
	local CHOCO = Color3.fromRGB(85, 45, 25)
	local MOLTEN = Color3.fromRGB(150, 70, 30)

	local function bake(me, t, rec)
		if rec.tortaBusy or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		rec.tortaBusy = true
		local item = rec.item
		local k = S.mul(item)
		local cR = item.colors[1] or ROCK
		local cL = item.colors[2] or LAVA
		local c = G.fxColor(item.fx, cL)
		local P = S.ground(G.pos(t))
		local L = 3
		S.hold(me, 2.2)
		local cone1 = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 3.6, 3.6), color = cR, mat = "Slate", life = L })
		local cone2 = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 2.4, 2.4), color = cR, mat = "Slate", life = L })
		local crater = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1.8, 1.8), color = cL, neon = true, life = L })
		local cake = S.part({ shape = "Cylinder", size = Vector3.new(2, 3.4, 3.4), color = CHOCO, mat = "Sand", transp = 1, life = L })
		local sugar = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 3.2, 3.2), color = Color3.new(1, 1, 1), mat = "Sand", transp = 1, life = L })
		local pool = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1, 1), color = MOLTEN, neon = true, transp = 1, life = L })
		-- rumble = il vulcano che trema, cake = dove sta il tortino (nil = non c'e'), pool = cioccolato fuso
		local st = { rumble = 0, cake = nil, crack = 0, pool = 0 }
		S.loop(function(dt, tt)
			if not cone1.Parent then
				return false
			end
			if me.model and me.model.Parent then
				local top = S.cf(me.model).Position + UP * (S.height(me.model) * 0.45)
				local j = Vector3.new(math.sin(tt * 50), 0, math.cos(tt * 43)) * 0.15 * st.rumble
				cone1.CFrame = CFrame.new(top + j + UP * 0.7) * Z90
				cone2.CFrame = CFrame.new(top + j + UP * 1.9) * Z90
				crater.CFrame = CFrame.new(top + j + UP * 2.55) * Z90
			end
			if st.cake then
				local s = 1 + st.crack * 0.25
				cake.Size = Vector3.new(2 * (1 - st.crack * 0.4), 3.4 * s, 3.4 * s)
				cake.CFrame = CFrame.new(st.cake + UP * 1) * Z90
				sugar.CFrame = CFrame.new(st.cake + UP * (2.05 - st.crack * 0.8)) * Z90
			end
			if st.pool > 0 then
				local r = 2 + st.pool * 8
				pool.Size = Vector3.new(0.2, r, r)
				pool.CFrame = CFrame.new(P + UP * 0.12) * Z90
				pool.Transparency = 0.15
			end
			return S.alive(rec)
		end, L)
		S.say(me.model, "SFORNO!", cL, 0.7)
		S.anim(0.5, function(a)
			st.rumble = a
		end)
		S.warn(P, 3.5, 1.0, c)
		S.seq({
			{ 0.45, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				st.rumble = 0
				local from = crater.Position + UP
				S.fx("geyser", { c = cL, pos = crater.Position, r = 1.5 })
				cake.Transparency = 0
				S.fly(cake, from, P + UP, 0.55, 12, function()
					st.cake = P
					sugar.Transparency = 1
				end, 2)
			end },
			{ 1.0, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				st.cake = P
				S.show("label", P + UP * 6, { tx = "PLOF!", c = CHOCO, size = 1.1 })
				S.fx("thud", { pos = P, r = 3 })
				S.hit(me, P, 3.5, 4 * k, { knock = 8, stun = 0.3, fx = item.fx, bag = rec })
				S.warn(P, 5, 0.7, c)
			end },
			{ 1.2, function()
				S.say(P + UP * 5, "CUORE CALDO!", cL, 0.7)
				S.anim(0.5, function(a)
					st.crack = a
					st.pool = S.ease.out(a) * 0.4
				end)
			end },
			{ 1.7, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.anim(0.3, function(a)
					st.pool = 0.4 + 0.1 * a
				end)
				S.show("label", P + UP * 7, { tx = "SCOTTA!", c = cL, size = 1.2 })
				S.hit(me, P, 5, 6 * k, { knock = 14, up = 6, slow = 1.5, fx = item.fx, bag = rec })
			end },
			{ 2.0, function()
				sugar.Transparency = 0
				S.show("sparkle", P + UP * 3, { c = Color3.new(1, 1, 1), n = 12 })
				S.say(P + UP * 6, "PERFETTO!", Color3.new(1, 1, 1), 0.7)
			end },
			{ 2.5, function()
				for _, p in ipairs({ cone1, cone2, crater, cake, sugar, pool }) do
					S.fade(p, 0.4)
				end
			end },
			{ 2.6, function()
				rec.tortaBusy = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 34,
				pause = 2.2,
				next = G.now() + 0.6,
				fn = function(me, t)
					return bake(me, t, rec)
				end,
			}
		end,
	}
end
