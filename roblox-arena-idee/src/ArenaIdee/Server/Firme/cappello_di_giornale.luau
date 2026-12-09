-- CAPPELLO DI GIORNALE (stella N, buff): col cappellino di carta in testa i colpi ti scivolano via e
-- tornano indietro, come sempre. In piu' accanto al nemico spunta la scala dell'imbianchino con in cima il
-- SECCHIO DELLA VERNICE, che traballa (cerchio d'avviso): "CHI HA LASCIATO QUI IL SECCHIO?". "SPLASH!":
-- il nemico resta tutto bianco e appiccicoso, e subito dopo il secchio vuoto gli cade in testa, "CLONK!",
-- e ci resta incastrato: "NON VEDO NIENTE!". Tu, col tuo cappello di giornale: "IO HO IL CAPPELLO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAPER = Color3.fromRGB(225, 222, 210)
	local INK = Color3.fromRGB(70, 70, 75)
	local LADDER = Color3.fromRGB(190, 150, 90)
	local TIN = Color3.fromRGB(170, 175, 185)

	local function paint(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local cP = item.colors[1] or PAPER
		local cI = item.colors[2] or INK
		local L = 3.6
		-- il cappello di carta in testa (due triangoli e la fascia)
		local hat = {
			S.part({ shape = "Wedge", size = Vector3.new(0.25, 1.5, 1.3), color = cP, life = L }),
			S.part({ shape = "Wedge", size = Vector3.new(0.25, 1.5, 1.3), color = cP, life = L }),
			S.part({ size = Vector3.new(2.7, 0.3, 0.35), color = cI, life = L }),
		}
		S.loop(function()
			if not (hat[1].Parent and u.alive and u.root) then
				return false
			end
			local hf = u.root.CFrame * CFrame.new(0, 3, 0)
			hat[1].CFrame = hf * CFrame.new(0.65, 0, 0) * CFrame.Angles(0, -math.pi / 2, 0)
			hat[2].CFrame = hf * CFrame.new(-0.65, 0, 0) * CFrame.Angles(0, math.pi / 2, 0)
			hat[3].CFrame = hf * CFrame.new(0, -0.7, 0)
			return true
		end, L)
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local white = G.fxColor(item.fx, Color3.fromRGB(245, 245, 240))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local B = P + side * 3
		local TOP = 8
		-- scala a libretto: due gambe inclinate e il ripiano in cima
		local legA = S.part({ size = Vector3.new(1.6, TOP + 0.6, 0.3), color = LADDER, mat = "Wood", life = L,
			cf = CFrame.lookAt(B + UP * (TOP / 2), B + UP * (TOP / 2) + d) * CFrame.new(0, 0, -1) * CFrame.Angles(-0.2, 0, 0) })
		local legB = S.part({ size = Vector3.new(1.6, TOP + 0.6, 0.3), color = LADDER, mat = "Wood", life = L,
			cf = CFrame.lookAt(B + UP * (TOP / 2), B + UP * (TOP / 2) + d) * CFrame.new(0, 0, 1) * CFrame.Angles(0.2, 0, 0) })
		local top = B + UP * TOP
		local bucket = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 1.6, 1.6), color = TIN, mat = "Metal", life = L })
		local st = { pos = top + UP * 0.9, rock = 0, tip = 0, on = nil }
		S.loop(function(dt, t)
			if not bucket.Parent then
				return false
			end
			if st.on then
				if not st.on.alive then
					st.on = nil
				else
					st.pos = G.pos(st.on) + UP * 2.8
				end
			end
			bucket.CFrame = CFrame.lookAt(st.pos, st.pos + d) * CFrame.Angles(0, 0, st.tip + math.sin(t * 22) * st.rock) * CFrame.Angles(0, 0, math.pi / 2)
			return true
		end, L)
		S.fx("spawn", { pos = B, r = 2.5, c = LADDER })
		S.say(top + UP * 2, "CHI HA LASCIATO QUI IL SECCHIO?", LADDER, 0.9)
		S.seq({
			{ 0.45, function()
				st.rock = 0.18
				S.warn(P, 3.5, 0.8, white)
			end },
			{ 1.25, function()
				if not (u.alive and bucket.Parent) then
					return
				end
				st.rock = 0
				S.anim(0.15, function(a)
					st.tip = 2.1 * a
					st.pos = (top + UP * 0.9):Lerp(top - side * 1.2 + UP * 1.4, a)
				end)
				local stream = S.part({ size = Vector3.new(1.2, TOP, 1.2), color = white, life = 0.6, cf = CFrame.new(P + UP * (TOP / 2) + side * 0.6) })
				S.fade(stream, 0.5)
				S.part({ shape = "Cylinder", size = Vector3.new(0.15, 6, 6), color = white, life = 2.2,
					cf = CFrame.new(P + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2) })
				S.show("label", P + UP * 7, { tx = "SPLASH!", c = white, size = 1.3 })
				local n, list = S.hit(u, P, 3.5, 8 * k, { knock = 2, slow = 2.5, stun = 0.4, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.show("tint", list[i].u, { c = white, dur = 2.2 })
				end
				S.warn(P, 2.8, 0.6, white)
			end },
			{ 1.5, function()
				S.say(u.model, "IO HO IL CAPPELLO!", cP, 0.8)
			end },
			{ 1.85, function()
				if not (u.alive and bucket.Parent) then
					return
				end
				local p0 = st.pos
				S.anim(0.2, function(a)
					st.pos = p0:Lerp(P + UP * 2.8, a * a)
					st.tip = 2.1 + 1.04 * a
				end)
				local n, list = S.hit(u, P, 2.8, 5 * k, { knock = 0, stun = 0.8, fx = item.fx, bag = bag })
				S.show("label", P + UP * 6, { tx = "CLONK!", c = TIN, size = 1.1 })
				if list[1] then
					st.on = list[1].u
					S.say(P + UP * 6, "NON VEDO NIENTE!", white, 0.8)
				end
			end },
			{ 3.0, function()
				st.on = nil
				S.fade(bucket, 0.3)
				S.fade(legA, 0.3)
				S.fade(legB, 0.3)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				paint(ps, item)
			end, "cappello di giornale")
		end,
	}
end
