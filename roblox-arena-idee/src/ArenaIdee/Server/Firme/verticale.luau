-- VERTICALE (stella K, shield): le suole che fanno rimbalzare i colpi restano. In piu' accanto a te spunta
-- un ginnasta di gomma A TESTA IN GIU' che cammina sulle mani verso il nemico, a passettini veloci ("HOP!
-- HOP! HOP!"). Si ferma, a terra si accende il cerchio dove arriveranno i piedi... e si ribalta in avanti
-- come una molla: "TAC!", le scarpe piombano sul nemico. Poi saluta "TA-DA!" e sparisce in una girandola.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(245, 245, 245)
	local SKIN = Color3.fromRGB(240, 195, 160)

	local function walker(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local sz = math.clamp(item.size or 1, 0.8, 1.3)
		local blue = item.colors[2] or Color3.fromRGB(60, 110, 230)
		local c = G.fxColor(item.fx, blue)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		local A = S.ground(G.pos(u) + d * 2)
		local reach = 6 * sz
		local v = P - A
		local walk = math.clamp(Vector3.new(v.X, 0, v.Z).Magnitude - reach, 0, 16)
		local B = A + d * walk
		-- pezzi: { parte, posizione locale } (origine = mani a terra, Y in alto verso i piedi)
		local function mk(size, color, x, y, z, shape)
			return { p = S.part({ size = size * sz, color = color, shape = shape, life = 3 }), o = Vector3.new(x, y, z) * sz }
		end
		local bits = {
			mk(Vector3.new(0.9, 0.5, 1.2), WHITE, -0.9, 0.25, 0),
			mk(Vector3.new(0.9, 0.5, 1.2), WHITE, 0.9, 0.25, 0),
			mk(Vector3.new(0.4, 1.6, 0.4), SKIN, -0.9, 1.2, 0),
			mk(Vector3.new(0.4, 1.6, 0.4), SKIN, 0.9, 1.2, 0),
			mk(Vector3.new(1.2, 1.2, 1.2), SKIN, 0, 1.2, 0, "Ball"),
			mk(Vector3.new(1.6, 2.2, 1), blue, 0, 2.9, 0),
			mk(Vector3.new(0.6, 2.2, 0.6), blue, -0.4, 5, 0),
			mk(Vector3.new(0.6, 2.2, 0.6), blue, 0.4, 5, 0),
			mk(Vector3.new(0.7, 0.5, 1.4), WHITE, -0.4, 6.3, -0.2),
			mk(Vector3.new(0.7, 0.5, 1.4), WHITE, 0.4, 6.3, -0.2),
		}
		local st = { pos = A, walk = 0, flip = 0, spin = 0 }
		S.loop(function(dt, t)
			if st.done or not bits[1].p.Parent then
				return false
			end
			local W = S.face(st.pos, d) * CFrame.Angles(0, st.spin, 0) * CFrame.Angles(-st.flip, 0, 0)
			local sw = math.sin(t * 16) * st.walk
			for i = 1, #bits do
				local b = bits[i]
				local o = b.o
				if i <= 2 then
					local s = (i == 1) and sw or -sw
					o = o + Vector3.new(0, math.max(0, s) * 0.5, -s * 0.6) * sz
				elseif i >= 6 then
					o = o + Vector3.new(math.sin(t * 8) * 0.15 * st.walk, 0, 0)
				end
				b.p.CFrame = W * CFrame.new(o)
			end
			return t < 3
		end, 3)
		S.fx("poof", { c = blue, pos = A, r = 2 })
		S.say(bits[10].p, "A TESTA IN GIU'!", blue, 0.7)
		st.walk = 1
		S.anim(0.9, function(a)
			st.pos = A:Lerp(B, a)
		end, function()
			st.walk = 0
		end)
		for i = 1, 3 do
			G.after(i * 0.28, function()
				if bits[5].p.Parent then
					S.say(bits[5].p, "HOP!", WHITE, 0.25)
				end
			end, "verticale hop")
		end
		local L = S.ground(B + d * reach)
		S.seq({
			{ 0.9, function()
				if u.alive then
					S.warn(L, 4 * sz, 0.65, c)
				end
			end },
			{ 1.55, function()
				if not (u.alive and bits[1].p.Parent) then
					return
				end
				S.anim(0.22, function(a)
					st.flip = (math.pi / 2) * a * a
				end, function()
					if not u.alive then
						return
					end
					S.show("label", L + UP * 5, { tx = "TAC!", c = WHITE, size = 1.4 })
					S.fx("thud", { pos = L, r = 4 * sz })
					S.shake(L, 0.7)
					S.hit(u, L, 4 * sz, 10 * k, { knock = 30, up = 10, fx = item.fx, bag = bag })
				end)
			end },
			{ 2.2, function()
				if not bits[1].p.Parent then
					return
				end
				S.say(bits[6].p, "TA-DA!", blue, 0.6)
				S.show("confetti", st.pos + UP * 3, { c = blue, c2 = WHITE, n = 10 })
				S.anim(0.5, function(a)
					st.spin = a * 12
					st.flip = (math.pi / 2) * (1 - a)
				end, function()
					st.done = true
					for i = 1, #bits do
						S.fade(bits[i].p, 0.2)
					end
				end)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			walker(ps, item)
		end,
	}
end
