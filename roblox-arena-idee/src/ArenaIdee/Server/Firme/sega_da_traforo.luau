-- SEGA DA TRAFORO (stella N, melee): i due tagli che confondono restano. Al primo colpo e poi ogni quarto
-- davanti al nemico si alza una TAVOLA di compensato e l'archetto ci ritaglia dentro un CUORE, "ZIGO ZIGO",
-- tra sbuffi di segatura. Il cuore di legno salta fuori, poi la tavola si ribalta sul nemico (il cerchio e'
-- l'avviso) e la sua testa spunta dal buco come in una sagoma per le foto: "CHE CARINO!". Resta li'
-- incastrato e confuso finche' la tavola non salta via: "CLAC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(215, 175, 120)
	local RED = Color3.fromRGB(200, 45, 50)
	local DARK = Color3.fromRGB(70, 45, 25)
	local PINK = Color3.fromRGB(255, 120, 160)
	local N = 16
	local HY = 0.6

	-- punto del cuore (t da 0 a 2 pi), centrato in (0, HY) sulla tavola
	local function heart(t)
		local x = 16 * math.sin(t) ^ 3
		local y = 13 * math.cos(t) - 5 * math.cos(2 * t) - 2 * math.cos(3 * t) - math.cos(4 * t)
		return x / 16 * 1.9, HY + y / 16 * 1.9
	end

	local function fret(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 40)
		if not (e and u.root) then
			return
		end
		w.traforoT = G.now() + 3.6
		local k = S.mul(item)
		local bag = { item = item }
		local cR = item.colors[1] or RED
		local cW = item.colors[2] or WOOD
		local c = G.fxColor(item.fx, PINK)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.6
		local BC = S.ground(P - d * 3.5) + UP * 3.5
		local CF0 = CFrame.fromMatrix(BC, -side, UP)
		local CF1 = CFrame.fromMatrix(P + UP * 3.7 - d * HY, -side, d)
		local st = { cf = CF0 - UP * 7, sawT = 0, saw = true }
		local board = S.part({ size = Vector3.new(7, 7, 0.3), color = cW, mat = "Wood", life = L })
		local dots = {}
		for i = 1, N do
			dots[i] = S.part({ size = Vector3.new(0.45, 0.45, 0.1), color = DARK, transp = 1, life = L })
		end
		local blade = S.part({ size = Vector3.new(0.08, 0.08, 2.4), color = Color3.fromRGB(220, 220, 225), life = L })
		local post = S.part({ size = Vector3.new(0.25, 3, 0.25), color = cR, mat = "Metal", life = L })
		local arch = S.part({ size = Vector3.new(0.25, 0.25, 2.4), color = cR, mat = "Metal", life = L })
		local grip = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 0.6, 0.6), color = cW, mat = "Wood", life = L })
		S.loop(function(dt, t)
			if not board.Parent then
				return false
			end
			board.CFrame = st.cf
			for i = 1, N do
				local x, y = heart(i / N * math.pi * 2)
				dots[i].CFrame = st.cf * CFrame.new(x, y, -0.18)
			end
			if st.saw then
				local x, y = heart(st.sawT * math.pi * 2)
				local p = (st.cf * CFrame.new(x, y, 0)).Position + d * (math.sin(t * 40) * 0.35)
				local f = CFrame.lookAt(p, p + d)
				blade.CFrame = f
				post.CFrame = f * CFrame.new(0, 1.5, 1.2)
				arch.CFrame = f * CFrame.new(0, 3, 0)
				grip.CFrame = f * CFrame.new(0, -0.7, 1.2) * CFrame.Angles(0, 0, math.pi / 2)
			end
			return true
		end, L)
		-- la tavola sale dal pavimento
		S.anim(0.3, function(a)
			st.cf = CF0 - UP * (7 * (1 - S.ease.out(a)))
		end)
		S.say(u.model, "ZIGO ZIGO!", c, 0.6)
		-- l'archetto ritaglia il cuore
		G.after(0.3, function()
			if not (u.alive and board.Parent) then
				return
			end
			local shown = 0
			S.anim(1, function(a)
				st.sawT = a
				local want = math.floor(a * N)
				while shown < want do
					shown = shown + 1
					dots[shown].Transparency = 0
					if shown % 4 == 0 then
						S.show("smoke", dots[shown].Position, { c = cW, n = 3 })
					end
				end
			end, function()
				st.saw = false
				S.fade(blade, 0.2)
				S.fade(post, 0.2)
				S.fade(arch, 0.2)
				S.fade(grip, 0.2)
				-- il cuore di legno salta fuori verso di te
				local hp = (CF0 * CFrame.new(0, HY, -0.3)).Position
				local hc = S.part({ size = Vector3.new(2.2, 2.2, 0.3), cf = CFrame.lookAt(hp, hp - d) * CFrame.Angles(0, 0, math.pi / 4), color = c, mat = "Wood", life = 1 })
				S.anim(0.6, function(a)
					if hc.Parent then
						hc.CFrame = CFrame.lookAt(hp - d * (4 * a) + UP * (3 * math.sin(a * math.pi)), hp - d * 5) * CFrame.Angles(0, 0, math.pi / 4 + a * 6)
					end
				end)
				S.fade(hc, 0.9)
				S.show("label", BC + UP * 5, { tx = "UN CUORE!", c = c, size = 0.9 })
			end)
		end, "traforo taglio")
		-- la tavola si ribalta sul nemico
		G.after(1.15, function()
			if u.alive and board.Parent then
				S.warn(P, 4, 0.75, c)
			end
		end, "traforo avviso")
		G.after(1.5, function()
			if not (u.alive and board.Parent) then
				return
			end
			S.anim(0.4, function(a)
				st.cf = CF0:Lerp(CF1, a) + UP * (3 * math.sin(a * math.pi))
			end, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "CHE CARINO!", c = c, size = 1.1 })
				S.show("sparkle", P + UP * 4, { c = PINK, n = 8 })
				local _, list = S.hit(u, P, 4, 6 * k, { knock = 0, stun = 1.2, fx = item.fx, bag = bag })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "confuse", 2.2, 1, u)
				end
			end)
		end, "traforo ribalta")
		-- la tavola salta via
		G.after(2.45, function()
			if u.alive and board.Parent then
				S.warn(P, 4.5, 0.6, c)
				S.say(P + UP * 6, "SCRICCHIOLA...", cW, 0.5)
			end
		end, "traforo scricchiola")
		G.after(3.05, function()
			if not (u.alive and board.Parent) then
				return
			end
			S.show("label", P + UP * 7, { tx = "CLAC!", c = c, size = 1.3 })
			S.show("props", P + UP * 3, { c = cW, n = 8, mode = "cube", size = 0.5 })
			S.hit(u, P, 4.5, 5 * k, { knock = 20, up = 14, fx = item.fx, bag = bag })
			local c0 = st.cf
			S.anim(0.45, function(a)
				st.cf = (c0 + UP * (8 * a) + d * (4 * a)) * CFrame.Angles(a * 5, 0, 0)
			end)
			S.fade(board, 0.45)
			for i = 1, N do
				S.fade(dots[i], 0.4)
			end
		end, "traforo clac")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.traforoT or 0) then
				return
			end
			fret(ps, item, w)
		end,
	}
end
