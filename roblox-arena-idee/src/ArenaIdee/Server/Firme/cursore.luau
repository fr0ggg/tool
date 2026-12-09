-- CURSORE (stella L, strike): il cursore che vola sul nemico e fa click resta. In piu' arriva una FRECCIA
-- del mouse gigante, bianca col bordo nero: "CLIC DESTRO!" e accanto al nemico si apre un menu a tendina
-- con tre voci. La freccia le scorre una a una, "COPIA?", "RINOMINA?"... e si ferma sull'ultima, che
-- diventa rossa: "ELIMINA!" (il cerchio sotto il nemico avvisa). Poi la freccia si tuffa di punta su di
-- lui, "CLICK!", e lo fa saltare via tutto sfarfallante. Il menu si chiude da solo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local BLACK = Color3.fromRGB(20, 20, 25)
	local GREY = Color3.fromRGB(215, 218, 225)
	local HOVER = Color3.fromRGB(120, 180, 255)
	local RED = Color3.fromRGB(240, 60, 60)
	local WORDS = { "COPIA?", "RINOMINA?", "ELIMINA!" }
	local H, W = 3.2, 2.6

	-- una freccia: triangolo (due cunei) + codino, punta all'origine verso il basso
	local function arrow(col, s, life)
		return {
			a = S.part({ shape = "Wedge", size = Vector3.new(0.3, H * s, W * s / 2), color = col, life = life }),
			b = S.part({ shape = "Wedge", size = Vector3.new(0.3, H * s, W * s / 2), color = col, life = life }),
			t = S.part({ size = Vector3.new(0.3, H * 0.75 * s, W * 0.32 * s), color = col, life = life }),
			s = s,
		}
	end
	local function placeArrow(ar, base)
		local F = base * CFrame.Angles(math.pi, 0, 0)
		local s = ar.s
		local mid = F * CFrame.new(0, -H * s / 2, 0)
		ar.a.CFrame = mid * CFrame.new(0, 0, -W * s / 4)
		ar.b.CFrame = mid * CFrame.new(0, 0, W * s / 4) * CFrame.Angles(0, math.pi, 0)
		ar.t.CFrame = F * CFrame.new(0, -H * s * 1.25, 0)
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cW = item.colors[1] or WHITE
			local cK = item.colors[2] or BLACK
			local c = G.fxColor(item.fx, RED)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.2
				local fill = arrow(cW, 1, L)
				local edge = arrow(cK, 1.18, L)
				local st = { tip = G.pos(u) + UP * 10, tilt = 0.5 }
				S.loop(function()
					if not fill.a.Parent then
						return false
					end
					local base = CFrame.fromMatrix(st.tip, d, UP) * CFrame.Angles(st.tilt, 0, 0)
					placeArrow(fill, base * CFrame.new(-0.15, 0, 0))
					placeArrow(edge, base * CFrame.new(0.1, -0.2, 0))
					return S.alive(rec)
				end, L)
				-- il menu a tendina accanto al nemico
				local M = P + side * 4 + UP * 6
				local back = S.part({ size = Vector3.new(0.2, 0.1, 0.1), color = cK, life = L })
				local rows = {}
				for i = 1, 3 do
					rows[i] = S.part({ size = Vector3.new(0.3, 0.1, 0.1), color = GREY, life = L, cf = CFrame.fromMatrix(M - UP * (i * 1.3), d, UP) })
				end
				local function rowPos(i)
					return M - UP * (i * 1.3) + side * 1.5 - d * 0.4
				end
				local from = st.tip
				S.anim(0.3, function(a)
					st.tip = from:Lerp(rowPos(1), S.ease.out(a)) + UP * 3 * math.sin(a * math.pi)
				end)
				S.say(P + side * 4 + UP * 9, "CLIC DESTRO!", cW, 0.6)
				S.seq({
					{ 0.25, function()
						S.anim(0.2, function(a)
							back.Size = Vector3.new(0.2, 4.4 * a + 0.1, 4.4 * a + 0.1)
							back.CFrame = CFrame.fromMatrix(M - UP * 2.6 + d * 0.2, d, UP)
							for i = 1, 3 do
								rows[i].Size = Vector3.new(0.3, 1 * a + 0.1, 4 * a + 0.1)
							end
						end)
					end },
				})
				for i = 1, 3 do
					G.after(0.4 + (i - 1) * 0.28, function()
						if not (S.alive(rec) and fill.a.Parent) then
							return
						end
						if i > 1 then
							rows[i - 1].Color = GREY
						end
						rows[i].Color = (i == 3) and c or HOVER
						local a0 = st.tip
						S.anim(0.15, function(a)
							st.tip = a0:Lerp(rowPos(i), a)
						end)
						S.say(fill.t, WORDS[i], (i == 3) and c or HOVER, 0.4)
						if i == 3 then
							-- la mira si blocca qui: da adesso il punto non cambia piu'
							if e and e.alive then
								P = S.ground(G.pos(e))
							end
							S.warn(P, 3.2, 0.75, c)
						end
					end, "cursore")
				end
				S.seq({
					{ 1.55, function()
						local a0 = st.tip
						S.anim(0.12, function(a)
							st.tip = a0:Lerp(P + UP * 0.3, a * a)
							st.tilt = 0.5 * (1 - a)
						end)
					end },
					{ 1.67, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "CLICK!", c = cW, size = 1.4 })
						S.show("glitch", P + UP * 2, { c = c, n = 8 })
						S.fx("pop", { c = c, pos = P + UP, r = 3 })
						S.hit(u, P, 3.2, 11 * k, { knock = 20, up = 22, stun = 0.5, fx = item.fx, bag = rec })
					end },
					{ 2.05, function()
						for i = 1, 3 do
							S.fade(rows[i], 0.3)
						end
						S.fade(back, 0.3)
						local a0 = st.tip
						S.anim(0.5, function(a)
							st.tip = a0 + UP * 9 * a
						end)
						for _, ar in ipairs({ fill, edge }) do
							S.fade(ar.a, 0.5)
							S.fade(ar.b, 0.5)
							S.fade(ar.t, 0.5)
						end
					end },
				})
			end, "cursore")
		end,
	}
end
