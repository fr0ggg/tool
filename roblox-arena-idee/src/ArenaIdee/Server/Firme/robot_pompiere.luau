-- ROBOT POMPIERE (stella N, beam): il getto d'acqua che spazza via resta. Al primo colpo e poi ogni quarto,
-- accanto a te spunta il robottino pompiere con la sirena in testa: "ALLARME! ALLARME!". Agita l'ESTINTORE
-- ("SHAKE SHAKE!"), tira la sicura ("PIN!")... e l'estintore gli scappa di mano! Vola a zig-zag sbuffando
-- fumo bianco fino al nemico (il cerchio e' l'avviso) e "PSSSH-BONK!": nuvola di polvere che rallenta.
-- Il robottino si gratta la testa: "...ERA CARICO."
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(220, 40, 40)
	local BLUE = Color3.fromRGB(60, 120, 255)
	local WHITE = Color3.fromRGB(245, 245, 245)
	local DARK = Color3.fromRGB(40, 40, 45)

	local function play(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 55)
		if not e then
			return
		end
		local k = S.mul(item)
		local cR = item.colors[1] or RED
		local c = G.fxColor(item.fx, WHITE)
		local L = 3.2
		local cf0 = u.root.CFrame * CFrame.new(3.5, 0, -1)
		local O = S.ground(cf0.Position)
		local d = G.flatDir(O, G.pos(e))
		local body = S.part({ size = Vector3.new(1.8, 2, 1.4), color = cR, mat = "Metal", life = L })
		local visor = S.part({ size = Vector3.new(1.4, 0.4, 0.2), color = Color3.fromRGB(120, 230, 255), neon = true, life = L })
		local siren = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = BLUE, neon = true, life = L })
		local ext = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 0.8, 0.8), color = cR, life = L })
		local nozzle = S.part({ size = Vector3.new(0.3, 0.3, 0.8), color = DARK, life = L })
		local pin = S.part({ size = Vector3.new(0.15, 0.5, 0.15), color = Color3.fromRGB(250, 210, 60), life = L })
		local st = { shake = 0, free = false, pos = nil, siren = true }
		S.loop(function(dt, t)
			if not body.Parent then
				return false
			end
			local f = CFrame.lookAt(O + UP * 1.1, O + UP * 1.1 + d)
			body.CFrame = f * CFrame.Angles(0, 0, math.sin(t * 30) * 0.05 * st.shake)
			visor.CFrame = f * CFrame.new(0, 0.5, -0.72)
			siren.CFrame = f * CFrame.new(0, 1.4, 0)
			if st.siren then
				siren.Color = (math.floor(t * 6) % 2 == 0) and BLUE or RED
			end
			if not st.free then
				local hand = f * CFrame.new(1.3, 0.2 + math.sin(t * 40) * 0.3 * st.shake, -0.4)
				ext.CFrame = hand * CFrame.Angles(0, 0, math.pi / 2)
				nozzle.CFrame = hand * CFrame.new(0, 0.9, -0.3)
				if pin.Parent and pin.Anchored and not st.pinGone then
					pin.CFrame = hand * CFrame.new(0, 1, 0.2)
				end
			elseif st.pos then
				local cf = CFrame.lookAt(st.pos, st.pos + (st.vel or d)) * CFrame.Angles(t * 12, 0, 0)
				ext.CFrame = cf * CFrame.Angles(0, math.pi / 2, 0)
				nozzle.CFrame = cf * CFrame.new(0, 0, -0.9)
			end
			return true
		end, L)
		S.say(body, "ALLARME! ALLARME!", cR, 0.7)
		local P = S.ground(G.pos(e))
		S.seq({
			{ 0.45, function()
				st.shake = 1
				S.say(ext, "SHAKE SHAKE!", WHITE, 0.5)
			end },
			{ 0.9, function()
				st.shake = 0
				st.pinGone = true
				if e.alive then
					P = S.ground(G.pos(e))
				end
				S.show("label", pin.Position + UP, { tx = "PIN!", c = Color3.fromRGB(250, 210, 60), size = 0.8 })
				S.fly(pin, pin.Position, pin.Position + UP * 3 - d * 3, 0.5, 3, function()
					S.remove(pin)
				end)
				S.warn(P, 4.5, 1.0, c)
			end },
			{ 1.0, function()
				if not u.alive then
					return
				end
				st.free = true
				S.say(body, "OPS! SCAPPA!", cR, 0.7)
				local A = ext.Position
				local side = Vector3.new(-d.Z, 0, d.X)
				local last = A
				local puff = 0
				S.anim(0.85, function(a)
					local p = A:Lerp(P + UP, a) + side * math.sin(a * math.pi * 3) * 3 * (1 - a) + UP * math.sin(a * math.pi) * 5
					st.vel = (p - last).Magnitude > 0.01 and (p - last).Unit or d
					last = p
					st.pos = p
					puff = puff + 1
					if puff % 6 == 0 then
						S.show("smoke", p, { c = WHITE, n = 2 })
					end
				end)
			end },
			{ 1.9, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "PSSSH-BONK!", c = cR, size = 1.3 })
				S.fx("cloud", { c = WHITE, pos = P, r = 5, time = 1.2 })
				S.fx("poof", { c = WHITE, pos = P + UP, r = 4 })
				local _, list = S.hit(u, P, 4.5, 8 * k, { knock = 14, fx = item.fx, bag = w })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "slow", 1.5)
				end
				S.fade(ext, 0.3)
				S.fade(nozzle, 0.3)
			end },
			{ 2.4, function()
				st.siren = false
				S.say(body, "...ERA CARICO.", cR, 0.7)
			end },
			{ 2.8, function()
				S.fade(body, 0.35)
				S.fade(visor, 0.35)
				S.fade(siren, 0.35)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() - (w.extT or -10) < 3.5 then
				return
			end
			w.extT = G.now()
			play(ps, item, w)
		end,
	}
end
