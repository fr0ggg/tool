-- SCIROPPO D'ACERO (stella P, shoot): gli spruzzi di sciroppo denso e appiccicoso restano. Al primo colpo e
-- poi ogni quinto, sopra il nemico compare una bottiglia gigante a testa in giu'... e non esce niente: "EH?".
-- Arriva una manona e le da' due pacche sul fondo, "PAT! PAT!", la bottiglia trema, una goccia si gonfia
-- sul tappo sempre di piu' (il cerchio ambra si allarga)... finche' "GLOOOP!": viene giu' tutto in una
-- volta e il nemico resta incollato in una pozza dorata.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SYRUP = Color3.fromRGB(200, 120, 30)
	local GLASS = Color3.fromRGB(235, 225, 210)
	local HAND = Color3.fromRGB(255, 205, 160)

	local function glop(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 45)
		if not e then
			return
		end
		w.glopT = G.now() + 3.3
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[1] or SYRUP
		local cG = item.colors[2] or GLASS
		local c = G.fxColor(item.fx, cS)
		local P = S.ground(G.pos(e))
		local H = 12
		local L = 3.4
		local body = S.part({ shape = "Cylinder", size = Vector3.new(4.5, 2.8, 2.8), color = cS, transp = 0.15, life = L })
		local neck = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 1.2, 1.2), color = cG, transp = 0.2, life = L })
		local hand = S.part({ size = Vector3.new(2.6, 0.9, 3), color = HAND, life = L })
		local drop = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = cS, transp = 0.1, life = L })
		local pool = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 0.5, 0.5), color = cS, transp = 1, life = L })
		local st = { y = H + 10, jig = 0, hand = 0, drop = 0.6, fall = 0, pool = 0, on = true }
		S.loop(function(dt, t)
			if not (st.on and body.Parent) then
				return false
			end
			local j = Vector3.new(math.sin(t * 45) * st.jig, 0, math.cos(t * 39) * st.jig)
			local top = P + UP * st.y + j
			body.CFrame = CFrame.new(top + UP * 2.6) * CFrame.Angles(0, 0, math.pi / 2)
			neck.CFrame = CFrame.new(top - UP * 0.4) * CFrame.Angles(0, 0, math.pi / 2)
			hand.CFrame = CFrame.new(top + UP * (5.3 + 2.5 * st.hand)) * CFrame.Angles(0, 0.4, 0)
			local s = st.drop
			drop.Size = Vector3.new(s, s * 1.15, s)
			drop.CFrame = CFrame.new(top - UP * (1.2 + s * 0.5 + st.fall * (st.y - 1)))
			if st.pool > 0 then
				local r = 9 * st.pool
				pool.Transparency = 0.15
				pool.Size = Vector3.new(0.2, r, r)
				pool.CFrame = CFrame.new(P + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2)
			end
			return u.alive
		end, L)
		S.anim(0.35, function(a)
			st.y = H + 10 * (1 - S.ease.out(a))
		end)
		S.say(P + UP * (H + 6), "EH?", cG, 0.5)
		-- due pacche sul fondo: la mano scende e risale
		local function pat(at)
			G.after(at, function()
				S.anim(0.2, function(a)
					st.hand = math.abs(math.cos(a * math.pi))
				end)
				G.after(0.1, function()
					st.jig = 0.35
					S.show("label", P + UP * (H + 8), { tx = "PAT!", c = HAND, size = 0.9 })
				end, "sciroppo pacca")
			end, "sciroppo mano")
		end
		st.hand = 1
		pat(0.45)
		pat(0.75)
		S.warn(P, 3, 1.2, c)
		S.anim(1.1, function(a)
			st.drop = 0.6 + 2.6 * a
		end)
		G.after(0.6, function()
			S.warn(P, 4.5, 1, c)
		end, "sciroppo avviso")
		S.seq({
			{ 1.6, function()
				if not u.alive then
					return
				end
				st.jig = 0
				S.anim(0.15, function(a)
					st.fall = a
				end, function()
					st.drop = 0.01
					drop.Transparency = 1
				end)
			end },
			{ 1.75, function()
				if not u.alive then
					return
				end
				S.anim(0.3, function(a)
					st.pool = S.ease.out(a)
				end)
				S.show("label", P + UP * 6, { tx = "GLOOOP!", c = cS, size = 1.5 })
				S.show("props", P + UP, { mode = "ball", c = cS, n = 8, size = 0.6 })
				local _, list = S.hit(u, P, 4.5, 9 * k, { knock = 2, slow = 2.5, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.status(list[i].u, "glue", 1.5, 1, u)
				end
				S.say(P + UP * (H + 5), "AH, ECCO.", cG, 0.7)
			end },
			{ 2.4, function()
				S.fade(body, 0.4)
				S.fade(neck, 0.4)
				S.fade(hand, 0.4)
			end },
			{ 3, function()
				S.fade(pool, 0.3)
			end },
			{ 3.35, function()
				st.on = false
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 5 ~= 1 or G.now() < (w.glopT or 0) then
				return
			end
			glop(ps, item, w)
		end,
	}
end
