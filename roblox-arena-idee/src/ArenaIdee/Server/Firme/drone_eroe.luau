-- DRONE DELL'EROE (stella Q, summon): il dronino giocattolo ronza sopra di te e punge con le freccette come
-- sempre. Ogni tanto fa "BIP BIP! UN REGALO!": tre PALLONCINI colorati volano dal drone fino al nemico e gli
-- si legano in testa col filo. Lui comincia a salire, "SU... SU...", tutto impacciato (il cerchio sotto di
-- lui e' l'avviso). Poi il drone tira tre freccette di gomma, "POP! POP! POP!", un palloncino alla volta,
-- e il nemico ricade giu' di botto: "TUMP!". Il drone lampeggia contento: "BIP! TUTTO SCOPPIATO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CYAN = Color3.fromRGB(60, 200, 255)
	local CRED = Color3.fromRGB(255, 80, 90)
	local CYEL = Color3.fromRGB(255, 215, 60)
	local CGRN = Color3.fromRGB(90, 220, 110)
	local WHITE = Color3.fromRGB(245, 245, 245)

	local function gift(me, t, rec)
		if not (t and t.alive and me.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, CYAN)
		local cols = { CRED, CYEL, item.colors[2] or CGRN }
		local P = S.ground(G.pos(t))
		local L = 2.8
		S.hold(me, 2.6)
		S.say(me.model, "BIP BIP! UN REGALO!", CYAN, 0.7)
		local balloons, strings = {}, {}
		for i = 1, 3 do
			balloons[i] = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.9, 1.6), color = cols[i], mat = "SmoothPlastic", pos = G.pos(me), life = L })
			strings[i] = S.part({ size = Vector3.new(0.06, 0.06, 1), color = WHITE, transp = 1, life = L })
		end
		local st = { tied = 0, popped = {} }
		S.loop(function(dt, tt)
			if not (balloons[1].Parent and t.alive and me.alive) then
				return false
			end
			local head = G.pos(t) + UP * 1.6
			for i = 1, 3 do
				if not st.popped[i] then
					local ang = i * 2.1 + tt * 1.5
					local want = head + Vector3.new(math.cos(ang) * 1.3, 3.4 + i * 0.4 + math.sin(tt * 3 + i) * 0.2, math.sin(ang) * 1.3)
					local a = math.min(1, st.tied)
					local p = G.pos(me):Lerp(want, a) + UP * (3 * math.sin(a * math.pi))
					balloons[i].CFrame = CFrame.new(p)
					local len = (p - head).Magnitude
					if a >= 1 and len > 0.2 then
						strings[i].Transparency = 0
						strings[i].Size = Vector3.new(0.06, 0.06, len)
						strings[i].CFrame = CFrame.lookAt((p + head) / 2, p)
					end
				end
			end
			return true
		end, L)
		S.anim(0.45, function(a)
			st.tied = a
		end, function()
			if not t.alive then
				return
			end
			S.say(P + UP * 7, "SU... SU...", WHITE, 0.8)
			S.warn(P, 3.4, 0.9, c)
		end)
		G.after(0.85, function()
			if t.alive and me.alive then
				S.status(t, "lift", 1.1)
			end
		end, "drone_eroe")
		-- tre freccette di gomma: un palloncino alla volta
		for i = 1, 3 do
			G.after(1.05 + (i - 1) * 0.25, function()
				if not (me.alive and balloons[i].Parent) then
					return
				end
				local dart = S.part({ size = Vector3.new(0.25, 0.25, 0.9), color = CRED, life = 0.5 })
				S.fly(dart, G.pos(me), balloons[i].Position, 0.2, 1, function()
					S.remove(dart)
					if not me.alive then
						return
					end
					st.popped[i] = true
					local bp = balloons[i].Position
					S.remove(balloons[i])
					S.remove(strings[i])
					S.show("label", bp + UP * 1.5, { tx = "POP!", c = cols[i], size = 0.8 })
					S.show("confetti", bp, { c = cols[i], c2 = WHITE, n = 6 })
					S.hit(me, P, 3.4, 2 * k, { knock = 0, fx = item.fx, bag = rec })
				end)
			end, "drone_eroe")
		end
		G.after(1.6, function()
			if me.alive then
				S.warn(P, 3.6, 0.65, c)
			end
		end, "drone_eroe")
		G.after(2.25, function()
			if not me.alive then
				return
			end
			S.show("label", P + UP * 6, { tx = "TUMP!", c = CYEL, size = 1.3 })
			S.fx("thud", { pos = P, r = 3 })
			S.hit(me, P, 3.6, 6 * k, { knock = 10, stun = 0.5, fx = item.fx, bag = rec })
			S.say(me.model, "BIP! TUTTO SCOPPIATO!", CYAN, 0.8)
			S.show("sparkle", me.model, { c = CYAN, c2 = WHITE, n = 10 })
			S.release(me)
		end, "drone_eroe")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 35,
				pause = 2.6,
				fn = function(me, t)
					return gift(me, t, rec)
				end,
			}
		end,
	}
end
