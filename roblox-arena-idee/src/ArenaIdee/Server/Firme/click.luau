-- CLIC (stella G, shoot): i due colpi secchi partono come sempre. Al primo clic e poi ogni tre, sopra il
-- nemico scende una gigantesca FRECCIA DEL MOUSE e attorno a lui si disegna il rettangolo azzurro della
-- selezione. "CLIC! CLIC!": doppio clic, il nemico viene afferrato e sollevato ("TRASCINA..."), accanto
-- spunta un cestino col coperchio aperto e la freccia lo lascia cadere dentro: "RILASCIA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local BLACK = Color3.fromRGB(20, 20, 20)
	local BLUE = Color3.fromRGB(70, 150, 255)

	local function drag(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, BLUE)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.5 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local BIN = S.ground(P + d * 6 + side * 2)
		-- la freccia: punta a cuneo bianca + gambo, con il bordo nero dietro; la punta tocca il nemico
		local TH, TL = 2.8, 2.2
		local tip = S.part({ shape = "Wedge", size = Vector3.new(0.4, TH, TL), color = WHITE, life = 2.3 })
		local edge = S.part({ shape = "Wedge", size = Vector3.new(0.3, TH + 0.6, TL + 0.5), color = BLACK, life = 2.3 })
		local stem = S.part({ size = Vector3.new(0.4, 1.7, 0.75), color = WHITE, life = 2.3 })
		local st = { pos = P + UP * 14 + side * 5, dip = 0 }
		local rot = CFrame.fromMatrix(Vector3.new(), -d, UP) * CFrame.Angles(math.pi + 0.45, 0, 0)
		S.loop(function(dt, t)
			if not tip.Parent then
				return false
			end
			local T = st.pos + UP * (5 - st.dip)
			local cf = CFrame.new(T) * rot * CFrame.new(0, -TH / 2, -TL / 2)
			tip.CFrame = cf
			edge.CFrame = CFrame.new(T) * rot * CFrame.new(-0.2, -(TH + 0.6) / 2 + 0.2, -(TL + 0.5) / 2 + 0.2)
			stem.CFrame = cf * CFrame.new(0, -TH / 2 - 0.6, 0.1) * CFrame.Angles(-0.4, 0, 0)
			return t < 2.3
		end, 2.4)
		local from = st.pos
		S.anim(0.3, function(a)
			st.pos = from:Lerp(P, S.ease.out(a))
		end)
		-- il rettangolo della selezione (avviso)
		local box = {}
		for i = 0, 3 do
			local a = i * math.pi / 2
			local n = Vector3.new(math.cos(a), 0, math.sin(a)) * 3
			box[#box + 1] = S.part({ size = Vector3.new(0.2, 0.1, 6.2), cf = CFrame.lookAt(P + n + UP * 0.08, P + n + UP * 0.08 + Vector3.new(-n.Z, 0, n.X)), color = c, neon = true, life = 0.9 })
		end
		box[5] = S.part({ size = Vector3.new(6, 0.06, 6), cf = S.face(P + UP * 0.05, d), color = c, transp = 0.7, life = 0.9 })
		S.warn(P, 3, 0.8, c)
		local function click(at)
			S.seq({ { at, function()
				S.anim(0.12, function(a)
					st.dip = math.sin(a * math.pi) * 1.2
				end)
				S.show("label", P + UP * 7, { tx = "CLIC!", c = WHITE, size = 0.8 })
			end } })
		end
		click(0.4)
		click(0.65)
		S.seq({
			{ 0.8, function()
				if not u.alive then
					return
				end
				S.say(tip, "TRASCINA...", c, 0.7)
				S.warn(BIN, 3, 0.7, c)
				-- afferrato: su, e spinto verso il cestino
				S.hit(u, P - (BIN - P).Unit * 1.5, 3.4, 6 * k, { knock = 26, up = 30, stun = 0.6, fx = item.fx, bag = w })
				local f0 = st.pos
				S.anim(0.6, function(a)
					st.pos = f0:Lerp(BIN, S.ease.inOut(a)) + UP * 3 * math.sin(a * math.pi)
				end)
				local bin = S.prop("street", "trashcan", { Color3.fromRGB(120, 130, 140), BLACK }, 3)
				S.place(bin, S.face(BIN, -d))
				S.grow(bin, 0.1, 1, 0.3)
				S.remove(bin, 1.6)
			end },
			{ 1.5, function()
				if not u.alive then
					return
				end
				S.show("label", BIN + UP * 6, { tx = "RILASCIA!", c = c, size = 1.1 })
				S.fx("thud", { pos = BIN, r = 3 })
				S.hit(u, BIN, 3, 6 * k, { knock = 10, fx = item.fx, bag = w })
			end },
			{ 1.9, function()
				S.fade(tip, 0.3)
				S.fade(stem, 0.3)
				S.fade(edge, 0.3)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return
			end
			drag(ps, item, w)
		end,
	}
end
