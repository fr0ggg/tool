-- GUANTI DA PORTIERE (stella R, shield): la parata che rimanda indietro i colpi resta. In piu' i due guanti
-- diventano GIGANTI e volano sopra il nemico: si scaldano battendo le mani, "CLAP! CLAP!" (il cerchio e'
-- l'avviso), poi scendono ai suoi lati e lo afferrano come un pallone: "PRESA!". Il guanto destro prende
-- la rincorsa e "RESPINTA!": lo spazza via con una manata. I guanti si salutano: "NON PASSA NESSUNO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)

	local function go(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or Color3.fromRGB(150, 230, 60)
		local c2 = item.colors[2] or Color3.fromRGB(30, 30, 30)
		local c = G.fxColor(item.fx, c1)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3
		local gl = S.prop("glove", "hand", { c1, c2 }, 4)
		local gr = S.prop("glove", "hand", { c1, c2 }, 4)
		S.remove(gl, L)
		S.remove(gr, L)
		local st = { gap = 4, y = 9, back = 0, fwd = false }
		S.loop(function()
			if not (gl.Parent and gr.Parent) then
				return false
			end
			local mid = P + UP * st.y
			S.place(gl, S.face(mid - side * st.gap, side))
			if st.fwd then
				local pr = P + UP * 2.5 - d * st.back
				S.place(gr, CFrame.lookAt(pr, pr + d) * CFrame.Angles(-math.pi / 2, 0, 0))
			else
				S.place(gr, S.face(mid + side * st.gap, -side))
			end
			return true
		end, L)
		S.warn(P, 3, 1.1, c)
		S.say(P + UP * 12, "PRONTI!", c1, 0.6)
		S.anim(0.7, function(a)
			st.gap = 1.2 + 3 * math.abs(math.cos(a * math.pi * 2))
		end)
		S.seq({
			{ 0.17, function()
				S.show("label", P + UP * 11, { tx = "CLAP!", c = c1, size = 0.8 })
			end },
			{ 0.52, function()
				S.show("label", P + UP * 11, { tx = "CLAP!", c = c1, size = 0.9 })
			end },
			{ 0.7, function()
				S.anim(0.3, function(a)
					st.y = 9 - 6.5 * S.ease.out(a)
					st.gap = 4.2 + 0.3 * a
				end)
			end },
			{ 1.1, function()
				S.anim(0.15, function(a)
					st.gap = 4.5 - 3.2 * a
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = "PRESA!", c = c1, size = 1.1 })
					S.hit(u, P, 3, 5 * k, { knock = 0, stun = 0.9, fx = item.fx, bag = bag })
				end)
			end },
			{ 1.35, function()
				st.fwd = true
				S.warn(P, 3.2, 0.6, c)
				S.anim(0.4, function(a)
					st.back = 6 * S.ease.out(a)
				end)
			end },
			{ 1.9, function()
				S.anim(0.12, function(a)
					st.back = 6 - 7 * a
					st.gap = 1.3 + 3 * a
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = "RESPINTA!", c = c1, size = 1.3 })
					S.fx("pop", { c = c1, pos = P + UP * 2, r = 3 })
					S.hit(u, P, 3.4, 8 * k, { knock = 32, up = 12, fx = item.fx, bag = bag })
				end)
			end },
			{ 2.3, function()
				S.say(gl, "NON PASSA NESSUNO!", c1, 0.6)
				S.fade(gl, 0.5)
				S.fade(gr, 0.5)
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
				go(ps, item)
			end, "guanti_portiere")
		end,
	}
end
