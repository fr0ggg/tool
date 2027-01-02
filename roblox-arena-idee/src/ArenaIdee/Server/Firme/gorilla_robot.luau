-- GORILLA ROBOT (stella R, summon): lo scimmione d'acciaio che salta addosso ai nemici resta. Ogni tanto pero'
-- dal cielo cala un GANCIO DA GRU appeso a una catena: "GANCIO!". Il gorilla ci salta su, lo afferra con una
-- manona e si dondola come su una liana, "OOH-OOH-BIP!", rasoterra sopra il cerchio di mezzo (chi c'e' viene
-- spazzato). In cima al dondolo molla la presa e piomba a pugni uniti sul nemico (secondo cerchio):
-- "CLANG-TONF!". Il gancio risale da solo e il gorilla si batte le nocche: "MANUTENZIONE FATTA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(150, 155, 165)
	local BLUE = Color3.fromRGB(70, 170, 255)

	local function swing(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cN = item.colors[2] or BLUE
		local c = G.fxColor(item.fx, cN)
		S.hold(me, 3.2)
		local A = S.ground(me.pos)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			d = me.facing or Vector3.new(0, 0, -1)
		end
		local E = P - d * 2
		local M = A:Lerp(E, 0.5)
		local H = M + UP * 16
		local h = S.height(model)
		local st = { top = H + UP * 20, grab = false, off = false }
		local chain = S.part({ size = Vector3.new(0.35, 0.35, 1), color = STEEL, mat = "Metal", life = 3.2 })
		local hook = S.part({ size = Vector3.new(1.2, 1.2, 0.5), color = Color3.fromRGB(240, 190, 40), mat = "Metal", life = 3.2 })
		S.say(model, "GANCIO!", cN, 0.6)
		S.warn(M, 3, 0.85, c)
		-- la catena scende dal cielo fino sopra la testa del gorilla
		S.anim(0.45, function(a)
			st.top = (H + UP * 20):Lerp(H, S.ease.out(a))
		end)
		S.loop(function()
			if not (chain.Parent and model.Parent and S.alive(rec)) then
				return false
			end
			local hand = st.grab and (me.pos + UP * (me.hover + h * 1.05)) or (A + UP * (h + 2))
			if st.off then
				hand = H - UP * 4
			end
			local len = (hand - H).Magnitude
			chain.Size = Vector3.new(0.35, 0.35, math.max(len, 0.5))
			chain.CFrame = CFrame.lookAt(H:Lerp(hand, 0.5), hand)
			hook.CFrame = CFrame.lookAt(hand, hand + d)
			return true
		end, 3.2)
		S.seq({
			{ 0.5, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.pose(model, "ArmR", CFrame.Angles(math.rad(-170), 0, 0), 0.2)
				S.anim(0.3, function(a)
					me.hover = 7 * S.ease.out(a)
				end, function()
					st.grab = true
				end)
			end },
			{ 0.85, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				st.grab = true
				S.say(model, "OOH-OOH-BIP!", cN, 0.6)
				S.warn(P, 4.5, 0.75, c)
				local seen = {}
				local last = me.pos + UP * 2
				S.anim(0.45, function(a)
					if not me.alive then
						return
					end
					me.pos = S.ground(A:Lerp(E, a))
					me.hover = 1.2 + 6 * (2 * a - 1) * (2 * a - 1)
					me.facing = d
					local now = me.pos + UP * (me.hover + 2)
					if me.hover < 4 then
						S.sweep(me, last, now, 2.6, 5 * k, { knock = 10, fx = item.fx, bag = rec }, seen)
					end
					last = now
				end)
			end },
			{ 1.3, function()
				st.grab = false
				st.off = true
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.pose(model, "ArmL", CFrame.Angles(math.rad(-150), 0, 0), 0.15)
				local from = me.pos
				S.anim(0.3, function(a)
					if me.alive then
						me.pos = S.ground(from:Lerp(P, a))
						me.hover = 7.2 * (1 - a * a)
					end
				end)
			end },
			{ 1.6, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				me.hover = 0
				S.show("label", P + UP * 7, { tx = "CLANG-TONF!", c = cN, size = 1.3 })
				S.show("smoke", P, { c = STEEL, n = 6 })
				S.shake(P, 1.2)
				S.hit(me, P, 4.5, 10 * k, { knock = 16, up = 10, fx = item.fx, bag = rec })
				S.pose(model, "ArmL", CFrame.new(), 0.3)
				S.pose(model, "ArmR", CFrame.new(), 0.3)
			end },
			{ 1.9, function()
				S.fade(chain, 0.6)
				S.fade(hook, 0.6)
				if me.alive and model.Parent then
					S.say(model, "MANUTENZIONE FATTA!", cN, 0.8)
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			if not u.model then
				return
			end
			u.special = { every = 7, range = 30, pause = 3.2, next = G.now() + 0.4, fn = function(me, t)
				return swing(me, t, rec)
			end }
		end,
	}
end
